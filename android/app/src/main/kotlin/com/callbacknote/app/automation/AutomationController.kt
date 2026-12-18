package com.callbacknote.app.automation

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import com.callbacknote.app.call.CallLogSource
import com.callbacknote.app.data.SettingsStore

enum class EnableOutcome { ENABLED, DISABLED, NEEDS_BUSINESS_NAME, NEEDS_MESSAGE, NEEDS_PERMISSION }

class AutomationController(
    private val settings: SettingsStore,
    private val callLog: CallLogSource,
    private val hasPermission: (String) -> Boolean,
) {
    constructor(context: Context, settings: SettingsStore, callLog: CallLogSource) : this(
        settings,
        callLog,
        { context.checkSelfPermission(it) == PackageManager.PERMISSION_GRANTED },
    )

    suspend fun setEnabled(enabled: Boolean): EnableOutcome {
        if (!enabled) {
            settings.setAutomation(false, null)
            return EnableOutcome.DISABLED
        }
        val current = settings.get()
        if (current.businessName.isBlank()) return EnableOutcome.NEEDS_BUSINESS_NAME
        val messagesReady = (current.smsEnabled || current.whatsAppEnabled) &&
            (!current.smsEnabled || current.smsTemplate.isNotBlank()) &&
            (!current.whatsAppEnabled || current.whatsAppTemplate.isNotBlank())
        if (!messagesReady) return EnableOutcome.NEEDS_MESSAGE

        val required = buildList {
            add(Manifest.permission.READ_PHONE_STATE)
            add(Manifest.permission.READ_CALL_LOG)
            if (current.smsEnabled) add(Manifest.permission.SEND_SMS)
        }
        if (!required.all(hasPermission)) return EnableOutcome.NEEDS_PERMISSION

        // Calls that are already in the call log never get a message.
        val newest = try {
            callLog.newestId()
        } catch (e: SecurityException) {
            return EnableOutcome.NEEDS_PERMISSION
        }
        settings.setAutomation(true, newest)
        return EnableOutcome.ENABLED
    }
}
