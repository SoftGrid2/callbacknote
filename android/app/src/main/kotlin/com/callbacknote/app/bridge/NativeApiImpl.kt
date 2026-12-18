package com.callbacknote.app.bridge

import android.app.NotificationManager
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.provider.Settings as AndroidSettings
import android.os.PowerManager
import android.telephony.SubscriptionManager
import com.callbacknote.app.CallBackNoteApp
import com.callbacknote.app.MainActivity
import com.callbacknote.app.R
import com.callbacknote.app.automation.EnableOutcome
import com.callbacknote.app.call.ResendOutcome
import com.callbacknote.app.data.ListNumberEntity
import com.callbacknote.app.data.ListType
import com.callbacknote.app.data.WhatsAppApp as StoredWhatsAppApp
import com.callbacknote.app.data.canMessage
import com.callbacknote.app.data.SmsStatus as StoredSmsStatus
import com.callbacknote.app.data.escapeLike
import com.callbacknote.app.device.OpenedPage
import com.callbacknote.app.device.PhoneBrands
import com.callbacknote.app.numbers.AddOutcome
import com.callbacknote.app.rules.MessageTemplate
import com.callbacknote.app.rules.NumberCheck
import com.callbacknote.app.sms.TestSmsOutcome
import com.google.i18n.phonenumbers.PhoneNumberUtil
import java.io.IOException
import java.text.Collator
import java.util.Locale
import com.callbacknote.app.permissions.AppPermission as StoredPermission
import com.callbacknote.app.permissions.PermissionState
import com.callbacknote.app.whatsapp.AndroidWhatsAppGateway
import com.callbacknote.app.whatsapp.Notifications
import com.callbacknote.app.whatsapp.WhatsAppLinks
import java.time.LocalDate
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

/** Answers requests from the Flutter UI. Contains no automation logic. */
class NativeApiImpl(
    private val activity: MainActivity,
    private val scope: CoroutineScope,
) : NativeApi {
    private val app = activity.application as CallBackNoteApp
    private val database = app.database
    private val settings = app.settings
    private val permissions = app.permissions
    private val whatsAppGateway = AndroidWhatsAppGateway(app)

    override fun getAppInfo(): AppInfo {
        val info = app.packageManager.getPackageInfo(app.packageName, 0)
        return AppInfo(name = app.getString(R.string.app_name), version = info.versionName.orEmpty())
    }

    override fun getSettings(callback: (Result<Settings>) -> Unit) =
        reply(callback) { settings.get().toBridge() }

    override fun updateSettings(patch: SettingsPatch, callback: (Result<Settings>) -> Unit) =
        reply(callback) { settings.update { it.with(patch) }.toBridge() }

    override fun setAutomationEnabled(enabled: Boolean, callback: (Result<EnableResult>) -> Unit) =
        reply(callback) {
            when (app.automation.setEnabled(enabled)) {
                EnableOutcome.ENABLED -> EnableResult.ENABLED
                EnableOutcome.DISABLED -> EnableResult.DISABLED
                EnableOutcome.NEEDS_BUSINESS_NAME -> EnableResult.NEEDS_BUSINESS_NAME
                EnableOutcome.NEEDS_MESSAGE -> EnableResult.NEEDS_MESSAGE
                EnableOutcome.NEEDS_PERMISSION -> EnableResult.NEEDS_PERMISSION
            }
        }

    override fun getPermissions(callback: (Result<List<PermissionInfo>>) -> Unit) =
        reply(callback) { permissionList() }

    override fun requestPermissions(
        permissions: List<AppPermission>,
        callback: (Result<List<PermissionInfo>>) -> Unit,
    ) = reply(callback) {
        val names = permissions.mapNotNull { this.permissions.androidName(it.mapTo()) }
            .filterNot(this.permissions::isGranted)
        if (names.isNotEmpty()) {
            activity.requestAndroidPermissions(names)
            settings.markAsked(names)
        }
        permissionList()
    }

    private suspend fun permissionList() = permissions.states(activity).map { (permission, state) ->
        PermissionInfo(
            permission = permission.mapTo(),
            status = when (state) {
                PermissionState.GRANTED -> PermissionStatus.GRANTED
                PermissionState.DENIED -> PermissionStatus.DENIED
                PermissionState.PERMANENTLY_DENIED -> PermissionStatus.PERMANENTLY_DENIED
                PermissionState.RESTRICTED -> PermissionStatus.RESTRICTED
            },
        )
    }

    override fun openSystemPage(page: SystemPage): Boolean {
        val appInfo = PhoneBrands.appInfoIntent(app)
        val choices = when (page) {
            SystemPage.APP_INFO -> listOf(appInfo)
            SystemPage.NOTIFICATIONS -> listOf(
                Intent(AndroidSettings.ACTION_APP_NOTIFICATION_SETTINGS)
                    .putExtra(AndroidSettings.EXTRA_APP_PACKAGE, app.packageName),
                appInfo,
            )
            SystemPage.OVERLAY -> listOf(
                Intent(
                    AndroidSettings.ACTION_MANAGE_OVERLAY_PERMISSION,
                    Uri.fromParts("package", app.packageName, null),
                ),
                appInfo,
            )
            // The mobile network page lists the SIM cards on most phones.
            SystemPage.SIM_SETTINGS -> listOf(
                Intent(AndroidSettings.ACTION_DATA_ROAMING_SETTINGS),
                Intent(AndroidSettings.ACTION_WIRELESS_SETTINGS),
            )
        }
        return choices.any { PhoneBrands.tryStart(activity, it) }
    }

    override fun getPhoneBrand(): PhoneBrand = PhoneBrands.current().mapTo()

    override fun openBatterySettings(): BatteryPage =
        when (PhoneBrands.openBatterySettings(activity)) {
            OpenedPage.AUTOSTART -> BatteryPage.AUTOSTART
            OpenedPage.APP_INFO -> BatteryPage.APP_INFO
            OpenedPage.NONE -> BatteryPage.NONE
        }

    override fun getHealth(callback: (Result<AppHealth>) -> Unit) = reply(callback) {
        val current = settings.get()
        val states = permissions.states(activity)
        val required = buildList {
            add(StoredPermission.PHONE)
            add(StoredPermission.CALL_LOG)
            if (current.smsEnabled) add(StoredPermission.SMS)
        }
        val phoneAllowed = states[StoredPermission.PHONE] == PermissionState.GRANTED
        AppHealth(
            missingPermissions = required.filter { states[it] != PermissionState.GRANTED }
                .map { it.mapTo<AppPermission>() },
            // Without the phone permission the SIM cards cannot be read; that alert comes first.
            noSim = phoneAllowed && current.smsEnabled && activeSimCount() == 0,
            smsPartsUsedToday = (
                database.dailyStats().get(LocalDate.now().toEpochDay())?.smsParts ?: 0
                ).toLong(),
            dailySmsLimit = current.dailySmsLimit.toLong(),
            notificationsBlocked = current.whatsAppEnabled &&
                states[StoredPermission.NOTIFICATIONS] != PermissionState.GRANTED,
            whatsAppInstalled = whatsAppGateway.isInstalled(current.whatsAppApp),
            installedWhatsAppApps = StoredWhatsAppApp.entries.filter(whatsAppGateway::isInstalled)
                .map { it.mapTo<WhatsAppApp>() },
            batteryUnrestricted = app.getSystemService(PowerManager::class.java)
                ?.isIgnoringBatteryOptimizations(app.packageName) == true,
        )
    }

    private fun activeSimCount(): Int = try {
        app.getSystemService(SubscriptionManager::class.java)?.activeSubscriptionInfoList?.size ?: 0
    } catch (e: SecurityException) {
        0
    }

    override fun getTodayStats(callback: (Result<TodayStats>) -> Unit) =
        reply(callback) { database.dailyStats().get(LocalDate.now().toEpochDay()).toBridge() }

    override fun getRecords(query: RecordQuery, callback: (Result<List<CallRecord>>) -> Unit) =
        reply(callback) {
            val smsStatus = when (query.filter) {
                RecordFilter.SENT -> StoredSmsStatus.SENT
                RecordFilter.FAILED -> StoredSmsStatus.FAILED
                RecordFilter.ALL, RecordFilter.SKIPPED -> null
            }
            val records = database.callRecords().find(
                smsStatus = smsStatus,
                onlySkipped = query.filter == RecordFilter.SKIPPED,
                search = escapeLike(query.search.trim()),
                limit = query.limit.toInt(),
            )
            val lists = listSets()
            records.map { it.toBridge(lists.first, lists.second) }
        }

    override fun getRecord(id: Long, callback: (Result<CallRecord?>) -> Unit) = reply(callback) {
        val lists = listSets()
        database.callRecords().get(id)?.toBridge(lists.first, lists.second)
    }

    /** Blocked and customer numbers, to mark the records. */
    private suspend fun listSets(): Pair<Set<String>, Set<String>> {
        val dao = database.listNumbers()
        return dao.numbers(ListType.BLOCKED).toSet() to dao.numbers(ListType.CUSTOMER).toSet()
    }

    override fun clearHistory(callback: (Result<Unit>) -> Unit) =
        reply(callback) { database.callRecords().deleteAll() }

    override fun saveTextFile(
        suggestedName: String,
        mimeType: String,
        content: String,
        callback: (Result<SaveFileResult>) -> Unit,
    ) = reply(callback) {
        val uri = activity.createDocument(suggestedName, mimeType)
            ?: return@reply SaveFileResult.CANCELLED
        withContext(Dispatchers.IO) {
            val stream = app.contentResolver.openOutputStream(uri, "wt")
                ?: throw IOException("The file could not be opened.")
            stream.use { it.write(content.toByteArray(Charsets.UTF_8)) }
        }
        SaveFileResult.SAVED
    }

    override fun resendSms(recordId: Long, callback: (Result<ResendResult>) -> Unit) =
        reply(callback) {
            when (app.callProcessor.resendSms(recordId)) {
                ResendOutcome.STARTED -> ResendResult.STARTED
                ResendOutcome.LIMIT_REACHED -> ResendResult.LIMIT_REACHED
                ResendOutcome.NOT_POSSIBLE -> ResendResult.NOT_POSSIBLE
            }
        }

    override fun openWhatsAppChat(recordId: Long, callback: (Result<OpenChatResult>) -> Unit) =
        reply(callback) {
            val record = database.callRecords().get(recordId)
            if (record == null || !record.canMessage) return@reply OpenChatResult.NOT_POSSIBLE
            val current = settings.get()
            if (!whatsAppGateway.isInstalled(current.whatsAppApp)) {
                return@reply OpenChatResult.NOT_INSTALLED
            }
            val text = MessageTemplate.render(
                current.whatsAppTemplate,
                current.businessName,
                record.callTimeMillis,
            )
            try {
                activity.startActivity(
                    WhatsAppLinks.chatIntent(record.number, text, current.whatsAppApp),
                )
            } catch (e: ActivityNotFoundException) {
                return@reply OpenChatResult.NOT_INSTALLED
            }
            app.getSystemService(NotificationManager::class.java)
                ?.cancel(Notifications.UNANSWERED_TAG, recordId.toInt())
            app.callProcessor.onChatOpened(recordId)
            OpenChatResult.OPENED
        }

    override fun openDialer(number: String): Boolean =
        PhoneBrands.tryStart(activity, Intent(Intent.ACTION_DIAL, Uri.fromParts("tel", number, null)))

    override fun sendTestSms(
        number: String,
        template: String,
        callback: (Result<TestSmsResult>) -> Unit,
    ) = reply(callback) {
        val current = settings.get()
        val check = app.numbers.check(number, current.defaultCountry)
        if (check !is NumberCheck.Messageable) {
            return@reply TestSmsResult(status = TestSmsStatus.INVALID_NUMBER)
        }
        val text = MessageTemplate.render(template, current.businessName, System.currentTimeMillis())
        when (val outcome = app.testSms.send(check.e164, text, current.simChoice)) {
            TestSmsOutcome.Sent -> TestSmsResult(status = TestSmsStatus.SENT)
            TestSmsOutcome.NoResult -> TestSmsResult(status = TestSmsStatus.NO_RESULT)
            is TestSmsOutcome.Failed -> TestSmsResult(
                status = TestSmsStatus.FAILED,
                failure = outcome.reason.mapTo<SmsFailure>(),
            )
        }
    }

    override fun formatTime(millis: Long): String =
        MessageTemplate.formatTime(millis)

    override fun getNumbers(
        list: NumberList,
        search: String,
        callback: (Result<List<ListedNumber>>) -> Unit,
    ) = reply(callback) { app.numberLists.find(list.toStored(), search).map { it.toBridge() } }

    override fun addNumber(
        list: NumberList,
        number: String,
        label: String?,
        callback: (Result<AddNumberResponse>) -> Unit,
    ) = reply(callback) {
        val country = settings.get().defaultCountry
        when (val outcome = app.numberLists.add(list.toStored(), number, label, country)) {
            is AddOutcome.Added -> AddNumberResponse(AddNumberResult.ADDED, outcome.e164)
            is AddOutcome.Duplicate -> AddNumberResponse(AddNumberResult.DUPLICATE, outcome.e164)
            AddOutcome.Invalid -> AddNumberResponse(AddNumberResult.INVALID)
        }
    }

    override fun removeNumber(list: NumberList, number: String, callback: (Result<Unit>) -> Unit) =
        reply(callback) { app.numberLists.remove(list.toStored(), number) }

    override fun restoreNumber(
        list: NumberList,
        entry: ListedNumber,
        callback: (Result<Unit>) -> Unit,
    ) = reply(callback) {
        app.numberLists.restore(
            ListNumberEntity(
                number = entry.number,
                type = list.toStored(),
                label = entry.label,
                addedAtMillis = entry.addedAtMillis,
            ),
        )
    }

    override fun getSimCards(callback: (Result<List<SimCard>>) -> Unit) = reply(callback) {
        try {
            app.getSystemService(SubscriptionManager::class.java)
                ?.activeSubscriptionInfoList
                .orEmpty()
                .sortedBy { it.simSlotIndex }
                .map { sim ->
                    val name = sim.displayName?.toString()?.takeIf { it.isNotBlank() }
                        ?: sim.carrierName?.toString().orEmpty()
                    SimCard(slot = sim.simSlotIndex.toLong(), name = name)
                }
        } catch (e: SecurityException) {
            emptyList()
        }
    }

    override fun getCountries(): List<Country> {
        val phoneUtil = PhoneNumberUtil.getInstance()
        val language = Locale.getDefault()
        val collator = Collator.getInstance(language)
        return phoneUtil.supportedRegions
            .map { code ->
                Country(
                    code = code,
                    name = Locale.Builder().setRegion(code).build().getDisplayCountry(language)
                        .ifBlank { code },
                    callingCode = phoneUtil.getCountryCodeForRegion(code).toLong(),
                )
            }
            .sortedWith(compareBy(collator) { it.name })
    }

    private fun <T> reply(callback: (Result<T>) -> Unit, work: suspend () -> T) {
        scope.launch {
            val result = try {
                Result.success(work())
            } catch (e: CancellationException) {
                throw e
            } catch (e: Exception) {
                Result.failure(e)
            }
            callback(result)
        }
    }
}
