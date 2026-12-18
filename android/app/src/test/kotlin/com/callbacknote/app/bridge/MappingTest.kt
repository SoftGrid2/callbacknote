package com.callbacknote.app.bridge

import com.callbacknote.app.data.AppSettings
import com.callbacknote.app.data.CallRecordEntity
import com.callbacknote.app.data.ListType
import com.callbacknote.app.data.AppThemeMode as StoredThemeMode
import com.callbacknote.app.data.SendingMode as StoredSendingMode
import com.callbacknote.app.data.SimChoice as StoredSimChoice
import com.callbacknote.app.data.SkipReason as StoredSkipReason
import com.callbacknote.app.data.SmsFailure as StoredSmsFailure
import com.callbacknote.app.data.SmsStatus as StoredSmsStatus
import com.callbacknote.app.data.WhatsAppApp as StoredWhatsAppApp
import com.callbacknote.app.data.WhatsAppStatus as StoredWhatsAppStatus
import org.junit.Assert.assertEquals
import org.junit.Test

class MappingTest {
    private inline fun <reified A : Enum<A>, reified B : Enum<B>> assertSameNames() =
        assertEquals(enumValues<A>().map { it.name }, enumValues<B>().map { it.name })

    @Test
    fun bridgeAndStoredEnumsMatch() {
        assertSameNames<SimChoice, StoredSimChoice>()
        assertSameNames<WhatsAppApp, StoredWhatsAppApp>()
        assertSameNames<SendingMode, StoredSendingMode>()
        assertSameNames<AppThemeMode, StoredThemeMode>()
        assertSameNames<SmsStatus, StoredSmsStatus>()
        assertSameNames<WhatsAppStatus, StoredWhatsAppStatus>()
        assertSameNames<SkipReason, StoredSkipReason>()
        assertSameNames<SmsFailure, StoredSmsFailure>()
        assertSameNames<AppPermission, com.callbacknote.app.permissions.AppPermission>()
        assertSameNames<PhoneBrand, com.callbacknote.app.device.PhoneBrand>()
    }

    @Test
    fun patchChangesOnlyTheGivenFields() {
        val before = AppSettings(smsTemplate = "a", whatsAppTemplate = "b", businessName = "Old")
        val after = before.with(SettingsPatch(businessName = "  New  ", smsEnabled = false))
        assertEquals(before.copy(businessName = "New", smsEnabled = false), after)
    }

    @Test
    fun listsMapToTheStoredTypes() {
        assertEquals(ListType.BLOCKED, NumberList.BLOCKED.toStored())
        assertEquals(ListType.CUSTOMER, NumberList.CUSTOMERS.toStored())
    }

    @Test
    fun recordsTellWhatCanBeDone() {
        val base = CallRecordEntity(
            callLogId = 1,
            number = "+919812345678",
            name = null,
            callTimeMillis = 0,
            smsStatus = StoredSmsStatus.FAILED,
            whatsAppStatus = StoredWhatsAppStatus.OFF,
        )
        val mobile = base.toBridge(blocked = setOf("+919812345678"), customers = emptySet())
        assertEquals(true, mobile.canMessage)
        assertEquals(true, mobile.isBlocked)
        assertEquals(false, mobile.isCustomer)

        val landline = base.copy(skipReason = StoredSkipReason.LANDLINE).toBridge(emptySet(), emptySet())
        assertEquals(false, landline.canMessage)
        val invalid = base.copy(number = "12").toBridge(emptySet(), emptySet())
        assertEquals(false, invalid.canMessage)
        // Blocked numbers can still be messaged by hand.
        val blocked = base.copy(skipReason = StoredSkipReason.BLOCKED).toBridge(emptySet(), emptySet())
        assertEquals(true, blocked.canMessage)
    }
}
