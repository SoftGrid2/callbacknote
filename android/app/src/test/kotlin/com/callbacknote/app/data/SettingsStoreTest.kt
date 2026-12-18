package com.callbacknote.app.data

import androidx.datastore.preferences.core.PreferenceDataStoreFactory
import java.io.File
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder

class SettingsStoreTest {
    @get:Rule
    val folder = TemporaryFolder()

    private fun TestScope.store() = SettingsStore(
        PreferenceDataStoreFactory.create(scope = backgroundScope) {
            File(folder.root, "settings.preferences_pb")
        },
        "Default text",
    )

    @Test
    fun firstRunUsesSafeDefaults() = runTest {
        val settings = store().get()
        assertFalse(settings.automationEnabled)
        assertEquals("", settings.businessName)
        assertEquals("Default text", settings.smsTemplate)
        assertEquals(90, settings.dailySmsLimit)
        assertEquals("IN", settings.defaultCountry)
        assertEquals(SendingMode.EVERYONE_EXCEPT_BLOCKED, settings.sendingMode)
    }

    @Test
    fun updateIsSaved() = runTest {
        val store = store()
        store.update { it.copy(businessName = "Patil Motors", themeMode = AppThemeMode.DARK) }
        assertEquals("Patil Motors", store.get().businessName)
        assertEquals(AppThemeMode.DARK, store.get().themeMode)
    }

    @Test
    fun invalidLimitIsRejectedAndNothingChanges() = runTest {
        val store = store()
        val result = runCatching { store.update { it.copy(dailySmsLimit = 0) } }
        assertTrue(result.exceptionOrNull() is IllegalArgumentException)
        assertEquals(90, store.get().dailySmsLimit)
    }
}
