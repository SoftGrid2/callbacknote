package com.callbacknote.app.automation

import android.Manifest
import com.callbacknote.app.call.CallLogEntry
import com.callbacknote.app.call.FakeCallLog
import com.callbacknote.app.data.memorySettings
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class AutomationControllerTest {
    private val callLog = FakeCallLog()
    private val granted = mutableSetOf(
        Manifest.permission.READ_PHONE_STATE,
        Manifest.permission.READ_CALL_LOG,
        Manifest.permission.SEND_SMS,
    )

    private fun store() = memorySettings()

    @Test
    fun turningOnStartsAfterTheNewestCall() = runTest {
        val settings = store()
        settings.update { it.copy(businessName = "Patil Motors") }
        callLog.entries += CallLogEntry(41, "9812345678", true, 0, 0, null, null)
        val controller = AutomationController(settings, callLog) { it in granted }

        assertEquals(EnableOutcome.ENABLED, controller.setEnabled(true))
        assertTrue(settings.get().automationEnabled)
        assertEquals(41L, settings.lastProcessedCallLogId())

        assertEquals(EnableOutcome.DISABLED, controller.setEnabled(false))
        assertFalse(settings.get().automationEnabled)
    }

    @Test
    fun staysOffUntilEverythingIsReady() = runTest {
        val settings = store()
        val controller = AutomationController(settings, callLog) { it in granted }
        assertEquals(EnableOutcome.NEEDS_BUSINESS_NAME, controller.setEnabled(true))

        settings.update { it.copy(businessName = "Patil Motors", smsTemplate = " ") }
        assertEquals(EnableOutcome.NEEDS_MESSAGE, controller.setEnabled(true))

        settings.update { it.copy(smsTemplate = "Text") }
        granted -= Manifest.permission.SEND_SMS
        assertEquals(EnableOutcome.NEEDS_PERMISSION, controller.setEnabled(true))

        // Without SMS, the SMS permission is not needed.
        settings.update { it.copy(smsEnabled = false) }
        assertEquals(EnableOutcome.ENABLED, controller.setEnabled(true))
        assertFalse(settings.get().smsEnabled)
    }

    @Test
    fun theNameCannotBeClearedWhileOn() = runTest {
        val settings = store()
        settings.update { it.copy(businessName = "Patil Motors") }
        AutomationController(settings, callLog) { it in granted }.setEnabled(true)

        val result = runCatching { settings.update { it.copy(businessName = "") } }
        assertTrue(result.exceptionOrNull() is IllegalArgumentException)
        assertEquals("Patil Motors", settings.get().businessName)
    }
}
