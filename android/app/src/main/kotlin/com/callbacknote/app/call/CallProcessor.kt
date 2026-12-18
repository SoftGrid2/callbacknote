package com.callbacknote.app.call

import android.util.Log
import androidx.room.withTransaction
import com.callbacknote.app.data.AppDatabase
import com.callbacknote.app.data.AppSettings
import com.callbacknote.app.data.CallRecordEntity
import com.callbacknote.app.data.DailyContactEntity
import com.callbacknote.app.data.ListType
import com.callbacknote.app.data.ProcessedCallEntity
import com.callbacknote.app.data.SettingsStore
import com.callbacknote.app.data.SkipReason
import com.callbacknote.app.data.SmsFailure
import com.callbacknote.app.data.SmsStatus
import com.callbacknote.app.data.WhatsAppStatus
import com.callbacknote.app.data.canMessage
import com.callbacknote.app.rules.Decision
import com.callbacknote.app.rules.MessageTemplate
import com.callbacknote.app.rules.NumberCheck
import com.callbacknote.app.rules.NumberClassifier
import com.callbacknote.app.rules.RuleInput
import com.callbacknote.app.rules.Rules
import com.callbacknote.app.rules.SmsLength
import com.callbacknote.app.rules.SmsPlan
import com.callbacknote.app.sms.SmsGateway
import com.callbacknote.app.sms.SmsPreparation
import com.callbacknote.app.sms.SmsRequest
import com.callbacknote.app.sms.SmsResultSink
import com.callbacknote.app.whatsapp.WhatsAppChat
import com.callbacknote.app.whatsapp.WhatsAppGateway
import java.time.Clock
import java.time.Instant
import java.time.LocalDate
import kotlinx.coroutines.delay
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock

/**
 * Finds unanswered outgoing calls in the call log and sends the follow-up messages. Safe to run any
 * number of times for the same call: each call log ID is processed once, enforced by the database.
 */
class CallProcessor(
    private val database: AppDatabase,
    private val settings: SettingsStore,
    private val callLog: CallLogSource,
    private val numbers: NumberClassifier,
    private val sms: SmsGateway,
    private val whatsApp: WhatsAppGateway,
    private val clock: Clock = Clock.systemDefaultZone(),
    private val wait: suspend (Long) -> Unit = { delay(it) },
    /** Never given phone numbers, names or message text. */
    private val log: (String) -> Unit = { Log.i("CallBackNote", it) },
) : SmsResultSink {

    private class Planned(val record: CallRecordEntity, val decision: Decision.Contact)

    suspend fun processNewCalls() = lock.withLock {
        database.callRecords().failStaleSms(clock.millis() - STALE_SMS_MILLIS)

        val current = settings.get()
        if (!current.automationEnabled) {
            log("Automation is off")
            return@withLock
        }
        var last = settings.lastProcessedCallLogId() ?: return@withLock

        // The phone writes the call log entry a moment after the call ends.
        wait(FIRST_WAIT_MILLIS)
        val newest = callLog.newestId() ?: return@withLock
        if (newest < last) {
            // The call log was cleared and its IDs start again. Entries in it now are all new, and
            // the age limit keeps old ones out.
            database.withTransaction {
                database.processedCalls().deleteAbove(newest)
                database.callRecords().detachCallLogIdsAbove(newest)
            }
            last = 0
            settings.setLastProcessedCallLogId(0)
        }

        var entries = callLog.entriesAfter(last)
        var retries = 0
        while (entries.isEmpty() && retries < RETRIES) {
            wait(RETRY_WAIT_MILLIS)
            entries = callLog.entriesAfter(last)
            retries++
        }
        log("${entries.size} new call log entries after $last")
        for (entry in entries.sortedBy { it.id }) {
            process(entry, current)
            settings.setLastProcessedCallLogId(entry.id)
        }
    }

    private suspend fun process(entry: CallLogEntry, current: AppSettings) {
        val now = clock.millis()
        val relevant = entry.isUnansweredOutgoing && now - entry.dateMillis <= MAX_AGE_MILLIS
        if (!relevant) {
            database.processedCalls().insert(ProcessedCallEntity(entry.id, now))
            log("Call ${entry.id}: answered, incoming or too old")
            return
        }

        val check = numbers.check(entry.number, current.defaultCountry)
        val e164 = when (check) {
            is NumberCheck.Messageable -> check.e164
            is NumberCheck.NotMessageable -> check.e164
        }
        val key = e164 ?: entry.number?.trim().orEmpty()
        val whatsAppInstalled = current.whatsAppEnabled && whatsApp.isInstalled(current.whatsAppApp)
        val smsText = render(current.smsTemplate, current, entry)
        val day = epochDay(entry.dateMillis)

        val planned = database.withTransaction {
            if (database.processedCalls().insert(ProcessedCallEntity(entry.id, now)) == -1L) {
                return@withTransaction null
            }
            database.dailyStats().add(day, unanswered = 1)

            val decision = Rules.decide(
                RuleInput(
                    number = check,
                    sendingMode = current.sendingMode,
                    isBlocked = e164 != null && database.listNumbers().contains(e164, ListType.BLOCKED),
                    isCustomer = e164 != null &&
                        database.listNumbers().contains(e164, ListType.CUSTOMER),
                    contactedToday = database.dailyContacts().exists(key, day),
                    smsEnabled = current.smsEnabled,
                    whatsAppAvailable = whatsAppInstalled,
                    smsPartsUsedToday = database.dailyStats().get(day)?.smsParts ?: 0,
                    smsPartsNeeded = SmsLength.count(smsText).parts,
                    dailySmsLimit = current.dailySmsLimit,
                ),
            )
            log("Call ${entry.id}: $decision")
            val base = CallRecordEntity(
                callLogId = entry.id,
                number = key,
                name = entry.cachedName?.trim()?.takeIf { it.isNotEmpty() },
                callTimeMillis = entry.dateMillis,
                smsStatus = SmsStatus.OFF,
                whatsAppStatus = WhatsAppStatus.OFF,
            )
            when (decision) {
                is Decision.Skip -> {
                    insertOncePerDay(
                        base.copy(
                            smsStatus = if (current.smsEnabled) SmsStatus.SKIPPED else SmsStatus.OFF,
                            whatsAppStatus = if (current.whatsAppEnabled) {
                                WhatsAppStatus.SKIPPED
                            } else {
                                WhatsAppStatus.OFF
                            },
                            skipReason = decision.reason,
                        ),
                    )
                    null
                }

                is Decision.Contact -> {
                    val record = base.copy(
                        smsStatus = when (decision.sms) {
                            SmsPlan.OFF -> SmsStatus.OFF
                            SmsPlan.SEND -> SmsStatus.SENDING
                            SmsPlan.LIMIT_REACHED -> SmsStatus.SKIPPED
                        },
                        whatsAppStatus = when {
                            !current.whatsAppEnabled -> WhatsAppStatus.OFF
                            !whatsAppInstalled -> WhatsAppStatus.NOT_INSTALLED
                            else -> WhatsAppStatus.NOTIFIED
                        },
                        skipReason = SkipReason.DAILY_LIMIT_REACHED.takeIf {
                            decision.sms == SmsPlan.LIMIT_REACHED
                        },
                        smsAttempt = 1,
                        // Lets a stuck SMS be marked as failed later if the app is killed now.
                        smsStartedAtMillis = now.takeIf { decision.sms == SmsPlan.SEND },
                    )
                    if (decision.reachesCustomer) {
                        database.dailyContacts().insert(DailyContactEntity(key, day))
                        Planned(record.copy(id = database.callRecords().insert(record)), decision)
                    } else {
                        insertOncePerDay(record)
                        null
                    }
                }
            }
        } ?: return

        // Messages go out only after the records are safely saved.
        val record = planned.record
        if (planned.decision.sms == SmsPlan.SEND) {
            sendSms(
                SmsRequest(
                    recordId = record.id,
                    attempt = 1,
                    number = key,
                    text = smsText,
                    sim = current.simChoice,
                    callAccount = entry.account,
                ),
            )
        }
        if (planned.decision.whatsApp) {
            whatsApp.showUnanswered(
                WhatsAppChat(
                    recordId = record.id,
                    title = record.name ?: key,
                    number = key,
                    text = render(current.whatsAppTemplate, current, entry),
                    app = current.whatsAppApp,
                ),
                openNow = current.openWhatsAppAutomatically,
            )
        }
    }

    /** Repeated calls on one day must not add the same record again. */
    private suspend fun insertOncePerDay(record: CallRecordEntity) {
        val day = LocalDate.ofEpochDay(epochDay(record.callTimeMillis))
        val from = day.atStartOfDay(clock.zone).toInstant().toEpochMilli()
        val to = day.plusDays(1).atStartOfDay(clock.zone).toInstant().toEpochMilli()
        if (!database.callRecords().existsBetween(record.number, record.skipReason, from, to)) {
            database.callRecords().insert(record)
        }
    }

    /** Sends an SMS for an existing record and keeps the record up to date. */
    suspend fun sendSms(request: SmsRequest) {
        val records = database.callRecords()
        when (val prepared = sms.prepare(request)) {
            is SmsPreparation.Failed -> {
                records.markSmsSending(request.recordId, request.attempt, 0, null, clock.millis())
                records.failSms(request.recordId, request.attempt, prepared.reason)
            }

            is SmsPreparation.Ready -> {
                // Saved before sending, because the first results can arrive very quickly.
                records.markSmsSending(
                    request.recordId,
                    request.attempt,
                    prepared.parts.size,
                    prepared.subscriptionId,
                    clock.millis(),
                )
                val refused = sms.dispatch(request, prepared)
                if (refused != null) {
                    records.failSms(request.recordId, request.attempt, refused)
                } else {
                    database.dailyStats().add(today(), smsParts = prepared.parts.size)
                }
            }
        }
    }

    override suspend fun onSmsPartResult(recordId: Long, attempt: Int, failure: SmsFailure?) {
        val records = database.callRecords()
        database.withTransaction {
            if (failure != null) {
                records.failSms(recordId, attempt, failure)
            } else if (records.addSentPart(recordId, attempt) == 1 &&
                records.completeSms(recordId, attempt) == 1
            ) {
                database.dailyStats().add(today(), smsSent = 1)
            }
        }
    }

    /**
     * "Send again" for a failed SMS. Uses the current SMS text, and the SIM of the first try when
     * it is still in the phone. The daily limit still applies.
     */
    suspend fun resendSms(recordId: Long): ResendOutcome = resendLock.withLock {
        val record = database.callRecords().get(recordId)
        if (record == null || record.smsStatus != SmsStatus.FAILED || !record.canMessage) {
            return@withLock ResendOutcome.NOT_POSSIBLE
        }
        val current = settings.get()
        val text = MessageTemplate.render(
            current.smsTemplate,
            current.businessName,
            record.callTimeMillis,
            clock.zone,
        )
        if (text.isBlank()) return@withLock ResendOutcome.NOT_POSSIBLE
        val used = database.dailyStats().get(today())?.smsParts ?: 0
        if (used + SmsLength.count(text).parts > current.dailySmsLimit) {
            return@withLock ResendOutcome.LIMIT_REACHED
        }
        log("Record $recordId: sending the SMS again")
        sendSms(
            SmsRequest(
                recordId = recordId,
                attempt = record.smsAttempt + 1,
                number = record.number,
                text = text,
                sim = current.simChoice,
                callAccount = null,
                subscriptionId = record.subscriptionId,
            ),
        )
        ResendOutcome.STARTED
    }

    /** Called when the user opened the chat. The app cannot know if they pressed Send. */
    suspend fun onChatOpened(recordId: Long) {
        database.withTransaction {
            if (database.callRecords().markChatOpened(recordId) == 1) {
                database.dailyStats().add(today(), chatsOpened = 1)
            }
        }
    }

    suspend fun onWhatsAppMissing(recordId: Long) =
        database.callRecords().setWhatsAppStatus(recordId, WhatsAppStatus.NOT_INSTALLED)

    private fun render(template: String, current: AppSettings, entry: CallLogEntry) =
        MessageTemplate.render(template, current.businessName, entry.dateMillis, clock.zone)

    private fun epochDay(millis: Long) =
        Instant.ofEpochMilli(millis).atZone(clock.zone).toLocalDate().toEpochDay()

    private fun today() = LocalDate.now(clock).toEpochDay()

    companion object {
        /** One processor at a time in this process, whatever started it. */
        private val lock = Mutex()

        /** A double tap on "Send again" sends one SMS: the second sees it is no longer failed. */
        private val resendLock = Mutex()

        const val MAX_AGE_MILLIS = 10 * 60 * 1000L
        const val STALE_SMS_MILLIS = 15 * 60 * 1000L
        const val FIRST_WAIT_MILLIS = 2_000L
        const val RETRY_WAIT_MILLIS = 1_500L
        const val RETRIES = 4
    }
}

enum class ResendOutcome { STARTED, LIMIT_REACHED, NOT_POSSIBLE }
