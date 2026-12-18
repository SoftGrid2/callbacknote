package com.callbacknote.app

import android.app.Application
import androidx.datastore.preferences.core.PreferenceDataStoreFactory
import androidx.datastore.preferences.preferencesDataStoreFile
import com.callbacknote.app.automation.AutomationController
import com.callbacknote.app.call.CallLogReader
import com.callbacknote.app.call.CallProcessor
import com.callbacknote.app.data.AppDatabase
import com.callbacknote.app.data.SettingsStore
import com.callbacknote.app.permissions.AppPermissions
import com.callbacknote.app.rules.NumberClassifier
import com.callbacknote.app.numbers.NumberLists
import com.callbacknote.app.sms.AndroidSmsGateway
import com.callbacknote.app.sms.TestSms
import java.time.LocalDate
import com.callbacknote.app.whatsapp.AndroidWhatsAppGateway
import com.callbacknote.app.whatsapp.Notifications
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob

/**
 * Owns the objects shared by the whole process. The background automation uses the same objects as
 * the UI, and neither needs a running Flutter engine.
 */
class CallBackNoteApp : Application() {
    /** For short work that must finish even after the screen that started it is gone. */
    val scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)

    val database: AppDatabase by lazy { AppDatabase.open(this) }

    val settings: SettingsStore by lazy {
        SettingsStore(
            PreferenceDataStoreFactory.create { preferencesDataStoreFile("settings") },
            getString(R.string.default_message),
        )
    }

    private val callLog by lazy { CallLogReader(this) }

    val numbers by lazy { NumberClassifier() }

    val callProcessor by lazy {
        CallProcessor(
            database = database,
            settings = settings,
            callLog = callLog,
            numbers = numbers,
            sms = smsGateway,
            whatsApp = AndroidWhatsAppGateway(this),
        )
    }

    private val smsGateway by lazy { AndroidSmsGateway(this) }

    val testSms by lazy {
        TestSms(smsGateway) { parts ->
            database.dailyStats().add(LocalDate.now().toEpochDay(), smsParts = parts)
        }
    }

    val numberLists by lazy { NumberLists(database.listNumbers(), numbers) }

    val automation by lazy { AutomationController(this, settings, callLog) }

    val permissions by lazy { AppPermissions(this, settings) }

    override fun onCreate() {
        super.onCreate()
        Notifications.createChannels(this)
    }
}
