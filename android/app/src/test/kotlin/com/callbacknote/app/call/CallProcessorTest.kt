package com.callbacknote.app.call

import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.callbacknote.app.data.AppDatabase
import com.callbacknote.app.data.AppSettings
import com.callbacknote.app.data.CallRecordEntity
import com.callbacknote.app.data.ListNumberEntity
import com.callbacknote.app.data.ListType
import com.callbacknote.app.data.SendingMode
import com.callbacknote.app.data.SettingsStore
import com.callbacknote.app.data.SkipReason
import com.callbacknote.app.data.SmsFailure
import com.callbacknote.app.data.SmsStatus
import com.callbacknote.app.data.WhatsAppStatus
import com.callbacknote.app.data.memorySettings
import com.callbacknote.app.rules.NumberClassifier
import java.time.Duration
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import kotlinx.coroutines.test.runTest
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith

@RunWith(AndroidJUnit4::class)
class CallProcessorTest {
    private val zone = ZoneId.of("Asia/Kolkata")
    private val clock = TestClock(Instant.parse("2026-03-10T06:30:00Z"), zone)
    private val callLog = FakeCallLog()
    private val sms = FakeSms()
    private val whatsApp = FakeWhatsApp()
    private lateinit var database: AppDatabase
    private lateinit var settings: SettingsStore
    private lateinit var processor: CallProcessor

    @Before
    fun open() {
        database = Room.inMemoryDatabaseBuilder(
            ApplicationProvider.getApplicationContext(),
            AppDatabase::class.java,
        ).build()
    }

    @After
    fun close() = database.close()

    /** Starts with the automation on, like after the user turned it on with an empty call log. */
    private suspend fun start(change: (AppSettings) -> AppSettings = { it }) {
        settings = memorySettings("Hello, this is {business_name}. Please call back.")
        settings.update { change(it.copy(businessName = "Patil Motors")) }
        settings.setAutomation(true, callLog.newestId())
        processor = CallProcessor(
            database = database,
            settings = settings,
            callLog = callLog,
            numbers = NumberClassifier(),
            sms = sms,
            whatsApp = whatsApp,
            clock = clock,
            wait = {},
        )
    }

    private fun call(
        id: Long,
        number: String = "98123 45678",
        outgoing: Boolean = true,
        duration: Long = 0,
        ago: Duration = Duration.ofSeconds(20),
        name: String? = null,
    ) {
        callLog.entries += CallLogEntry(
            id = id,
            number = number,
            outgoing = outgoing,
            durationSeconds = duration,
            dateMillis = clock.millis() - ago.toMillis(),
            cachedName = name,
            account = null,
        )
    }

    private suspend fun records(): List<CallRecordEntity> =
        database.callRecords().find(null, false, "", 100).reversed()

    private suspend fun stats() =
        database.dailyStats().get(LocalDate.now(clock).toEpochDay())

    @Test
    fun unansweredCallSendsOneSmsAndShowsWhatsApp() = runTest {
        start()
        call(1, name = "Asha Kulkarni")
        processor.processNewCalls()

        assertEquals(listOf("+919812345678"), sms.dispatched.map { it.number })
        assertEquals("Hello, this is Patil Motors. Please call back.", sms.dispatched[0].text)
        val (chat, openNow) = whatsApp.shown.single()
        assertEquals("Asha Kulkarni", chat.title)
        assertEquals(false, openNow)

        val record = records().single()
        assertEquals(SmsStatus.SENDING, record.smsStatus)
        assertEquals(WhatsAppStatus.NOTIFIED, record.whatsAppStatus)
        assertEquals(1, record.smsPartsTotal)
        assertEquals(7, record.subscriptionId)
        assertEquals(1, stats()?.unansweredCalls)
        assertEquals(1, stats()?.smsParts)
    }

    @Test
    fun answeredAndIncomingCallsSendNothing() = runTest {
        start()
        call(1, duration = 35)
        call(2, outgoing = false)
        call(3, outgoing = false, duration = 60)
        processor.processNewCalls()

        assertTrue(sms.dispatched.isEmpty())
        assertTrue(whatsApp.shown.isEmpty())
        assertTrue(records().isEmpty())
        assertEquals(3L, settings.lastProcessedCallLogId())
    }

    @Test
    fun repeatedBroadcastsForOneCallSendOnce() = runTest {
        start()
        call(1)
        repeat(3) { processor.processNewCalls() }
        // Even if the saved position is lost, the database still refuses the same call.
        settings.setLastProcessedCallLogId(0)
        processor.processNewCalls()

        assertEquals(1, sms.dispatched.size)
        assertEquals(1, whatsApp.shown.size)
        assertEquals(1, records().size)
        assertEquals(1, stats()?.unansweredCalls)
    }

    @Test
    fun sameNumberGetsOneMessagePerDay() = runTest {
        start()
        call(1, number = "9812345678")
        processor.processNewCalls()
        call(2, number = "+91 98123 45678")
        processor.processNewCalls()
        call(3, number = "098123 45678")
        processor.processNewCalls()

        assertEquals(1, sms.dispatched.size)
        assertEquals(1, whatsApp.shown.size)
        // One skip record, not one for every repeated call.
        assertEquals(
            listOf(null, SkipReason.ALREADY_MESSAGED_TODAY),
            records().map { it.skipReason },
        )
        assertEquals(3, stats()?.unansweredCalls)

        clock.now = clock.now.plus(Duration.ofDays(1))
        call(4)
        processor.processNewCalls()
        assertEquals(2, sms.dispatched.size)
    }

    @Test
    fun blockedNumbersGetNothing() = runTest {
        start()
        database.listNumbers().insert(ListNumberEntity("+919812345678", ListType.BLOCKED, null, 0))
        call(1)
        call(2)
        processor.processNewCalls()

        assertTrue(sms.dispatched.isEmpty())
        assertTrue(whatsApp.shown.isEmpty())
        val record = records().single()
        assertEquals(SkipReason.BLOCKED, record.skipReason)
        assertEquals(SmsStatus.SKIPPED, record.smsStatus)
        assertEquals(WhatsAppStatus.SKIPPED, record.whatsAppStatus)
    }

    @Test
    fun customerModeSendsOnlyToCustomers() = runTest {
        start { it.copy(sendingMode = SendingMode.ONLY_CUSTOMERS) }
        database.listNumbers().insert(ListNumberEntity("+919811111111", ListType.CUSTOMER, null, 0))
        call(1, number = "9822222222")
        call(2, number = "9811111111")
        processor.processNewCalls()

        assertEquals(listOf("+919811111111"), sms.dispatched.map { it.number })
        assertEquals(SkipReason.NOT_CUSTOMER, records().first().skipReason)
    }

    @Test
    fun dailyLimitStopsSmsButNotWhatsApp() = runTest {
        start { it.copy(dailySmsLimit = 2) }
        call(1, number = "9811111111")
        call(2, number = "9822222222")
        call(3, number = "9833333333")
        processor.processNewCalls()

        assertEquals(2, sms.dispatched.size)
        assertEquals(3, whatsApp.shown.size)
        val last = records().last()
        assertEquals(SmsStatus.SKIPPED, last.smsStatus)
        assertEquals(SkipReason.DAILY_LIMIT_REACHED, last.skipReason)
        assertEquals(WhatsAppStatus.NOTIFIED, last.whatsAppStatus)
    }

    @Test
    fun dailyLimitCountsSmsParts() = runTest {
        start { it.copy(dailySmsLimit = 3, smsTemplate = "{business_name} " + "a".repeat(200)) }
        call(1, number = "9811111111")
        call(2, number = "9822222222")
        processor.processNewCalls()

        assertEquals(1, sms.dispatched.size)
        assertEquals(2, stats()?.smsParts)
    }

    @Test
    fun oldAndPreviousCallsAreIgnored() = runTest {
        call(1)
        start()
        call(2, number = "9822222222", ago = Duration.ofMinutes(11))
        processor.processNewCalls()

        assertTrue(sms.dispatched.isEmpty())
        assertTrue(records().isEmpty())
    }

    @Test
    fun nothingHappensWhileTurnedOff() = runTest {
        start()
        settings.setAutomation(false, null)
        call(1)
        processor.processNewCalls()

        assertTrue(sms.dispatched.isEmpty())
        assertNull(stats())
    }

    @Test
    fun waitsForTheCallLogEntry() = runTest {
        start()
        callLog.hiddenReads = 2
        call(1)
        processor.processNewCalls()
        assertEquals(1, sms.dispatched.size)
    }

    @Test
    fun specialNumbersAreSkipped() = runTest {
        start()
        call(1, number = "112")
        call(2, number = "020 2612 3456")
        call(3, number = "12")
        processor.processNewCalls()

        assertTrue(sms.dispatched.isEmpty())
        assertEquals(
            listOf(SkipReason.SERVICE_NUMBER, SkipReason.LANDLINE, SkipReason.INVALID_NUMBER),
            records().map { it.skipReason },
        )
    }

    @Test
    fun smsIsSentOnlyWhenEveryPartSucceeds() = runTest {
        start { it.copy(smsTemplate = "a".repeat(200)) }
        call(1)
        processor.processNewCalls()
        val id = records().single().id

        processor.onSmsPartResult(id, 1, null)
        assertEquals(SmsStatus.SENDING, records().single().smsStatus)
        processor.onSmsPartResult(id, 1, null)
        assertEquals(SmsStatus.SENT, records().single().smsStatus)
        processor.onSmsPartResult(id, 1, null)
        assertEquals(1, stats()?.smsSent)
    }

    @Test
    fun aFailedPartFailsTheSmsWithItsReason() = runTest {
        start { it.copy(smsTemplate = "a".repeat(200)) }
        call(1)
        processor.processNewCalls()
        val id = records().single().id

        processor.onSmsPartResult(id, 1, SmsFailure.NO_SIGNAL)
        processor.onSmsPartResult(id, 1, null)
        processor.onSmsPartResult(id, 1, null)
        // A result for an older attempt changes nothing.
        processor.onSmsPartResult(id, 0, SmsFailure.AIRPLANE_MODE)

        val record = records().single()
        assertEquals(SmsStatus.FAILED, record.smsStatus)
        assertEquals(SmsFailure.NO_SIGNAL, record.smsFailure)
        assertEquals(0, stats()?.smsSent)
    }

    @Test
    fun noSimFailsAtOnceAndUsesNoLimit() = runTest {
        start()
        sms.prepareFailure = SmsFailure.NO_SIM
        call(1)
        processor.processNewCalls()

        val record = records().single()
        assertEquals(SmsStatus.FAILED, record.smsStatus)
        assertEquals(SmsFailure.NO_SIM, record.smsFailure)
        assertEquals(0, stats()?.smsParts)
        assertEquals(1, whatsApp.shown.size)
    }

    @Test
    fun missingWhatsAppDoesNotStopSms() = runTest {
        start()
        whatsApp.installed = false
        call(1)
        processor.processNewCalls()

        assertEquals(1, sms.dispatched.size)
        assertTrue(whatsApp.shown.isEmpty())
        assertEquals(WhatsAppStatus.NOT_INSTALLED, records().single().whatsAppStatus)
    }

    @Test
    fun chatOpenedIsCountedOnce() = runTest {
        start()
        call(1)
        processor.processNewCalls()
        val id = records().single().id
        processor.onChatOpened(id)
        processor.onChatOpened(id)

        assertEquals(WhatsAppStatus.CHAT_OPENED, records().single().whatsAppStatus)
        assertEquals(1, stats()?.chatsOpened)
    }

    @Test
    fun aResetCallLogStillWorks() = runTest {
        start()
        settings.setLastProcessedCallLogId(500)
        call(3)
        processor.processNewCalls()
        assertEquals(1, sms.dispatched.size)
    }

    @Test
    fun aStuckSmsIsMarkedFailedLater() = runTest {
        start()
        call(1)
        processor.processNewCalls()
        clock.now = clock.now.plus(Duration.ofMinutes(16))
        processor.processNewCalls()

        assertEquals(SmsStatus.FAILED, records().single().smsStatus)
        assertEquals(SmsFailure.UNKNOWN, records().single().smsFailure)
    }

    private suspend fun failedRecord(): CallRecordEntity {
        sms.prepareFailure = SmsFailure.NO_SIGNAL
        call(1)
        processor.processNewCalls()
        sms.prepareFailure = null
        return records().single().also { assertEquals(SmsStatus.FAILED, it.smsStatus) }
    }

    @Test
    fun sendAgainUsesTheNextAttemptAndTheSameSim() = runTest {
        start()
        val record = failedRecord()
        database.callRecords().markSmsSending(record.id, record.smsAttempt, 0, 3, clock.millis())
        database.callRecords().failSms(record.id, record.smsAttempt, SmsFailure.NO_SIGNAL)

        assertEquals(ResendOutcome.STARTED, processor.resendSms(record.id))

        val request = sms.dispatched.single()
        assertEquals(record.smsAttempt + 1, request.attempt)
        assertEquals(3, request.subscriptionId)
        assertEquals("+919812345678", request.number)
        val updated = records().single()
        assertEquals(SmsStatus.SENDING, updated.smsStatus)
        assertNull(updated.smsFailure)

        // A result of the old attempt changes nothing.
        processor.onSmsPartResult(record.id, record.smsAttempt, SmsFailure.NO_SIGNAL)
        assertEquals(SmsStatus.SENDING, records().single().smsStatus)
        processor.onSmsPartResult(record.id, request.attempt, null)
        assertEquals(SmsStatus.SENT, records().single().smsStatus)
        assertEquals(1, stats()?.smsSent)
    }

    @Test
    fun sendAgainTwiceSendsOnce() = runTest {
        start()
        val record = failedRecord()
        assertEquals(ResendOutcome.STARTED, processor.resendSms(record.id))
        assertEquals(ResendOutcome.NOT_POSSIBLE, processor.resendSms(record.id))
        assertEquals(1, sms.dispatched.size)
    }

    @Test
    fun sendAgainKeepsTheDailyLimit() = runTest {
        start { it.copy(dailySmsLimit = 1) }
        val record = failedRecord()
        database.dailyStats().add(LocalDate.now(clock).toEpochDay(), smsParts = 1)
        assertEquals(ResendOutcome.LIMIT_REACHED, processor.resendSms(record.id))
        assertTrue(sms.dispatched.isEmpty())
    }

    @Test
    fun sendAgainOnlyForFailedSms() = runTest {
        start()
        call(1)
        call(2, number = "1800 123 4567")
        processor.processNewCalls()
        val (sending, service) = records()
        assertEquals(ResendOutcome.NOT_POSSIBLE, processor.resendSms(sending.id))
        assertEquals(ResendOutcome.NOT_POSSIBLE, processor.resendSms(service.id))
        assertEquals(ResendOutcome.NOT_POSSIBLE, processor.resendSms(999))
        assertEquals(1, sms.dispatched.size)
    }
}
