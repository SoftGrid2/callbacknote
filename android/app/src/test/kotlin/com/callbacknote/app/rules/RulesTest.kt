package com.callbacknote.app.rules

import com.callbacknote.app.data.SendingMode
import com.callbacknote.app.data.SkipReason
import org.junit.Assert.assertEquals
import org.junit.Test

class RulesTest {
    private val base = RuleInput(
        number = NumberCheck.Messageable("+919812345678"),
        sendingMode = SendingMode.EVERYONE_EXCEPT_BLOCKED,
        isBlocked = false,
        isCustomer = false,
        contactedToday = false,
        smsEnabled = true,
        whatsAppAvailable = true,
        smsPartsUsedToday = 0,
        smsPartsNeeded = 1,
        dailySmsLimit = 90,
    )

    private fun skip(reason: SkipReason) = Decision.Skip(reason)

    @Test
    fun everyoneModeSendsBoth() =
        assertEquals(Decision.Contact(SmsPlan.SEND, whatsApp = true), Rules.decide(base))

    @Test
    fun invalidNumbersComeFirst() = assertEquals(
        skip(SkipReason.SERVICE_NUMBER),
        Rules.decide(
            base.copy(
                number = NumberCheck.NotMessageable(SkipReason.SERVICE_NUMBER, null),
                isBlocked = true,
            ),
        ),
    )

    @Test
    fun blockedNumbersAreSkippedInBothModes() {
        assertEquals(skip(SkipReason.BLOCKED), Rules.decide(base.copy(isBlocked = true)))
        assertEquals(
            skip(SkipReason.BLOCKED),
            Rules.decide(
                base.copy(
                    isBlocked = true,
                    isCustomer = true,
                    sendingMode = SendingMode.ONLY_CUSTOMERS,
                ),
            ),
        )
    }

    @Test
    fun customerModeSendsOnlyToCustomers() {
        val mode = base.copy(sendingMode = SendingMode.ONLY_CUSTOMERS)
        assertEquals(skip(SkipReason.NOT_CUSTOMER), Rules.decide(mode))
        assertEquals(
            Decision.Contact(SmsPlan.SEND, true),
            Rules.decide(mode.copy(isCustomer = true)),
        )
    }

    @Test
    fun oneMessagePerNumberPerDay() = assertEquals(
        skip(SkipReason.ALREADY_MESSAGED_TODAY),
        // Checked before the limit, so the reason is the useful one.
        Rules.decide(base.copy(contactedToday = true, smsPartsUsedToday = 90)),
    )

    @Test
    fun dailyLimitStopsOnlySms() {
        val full = base.copy(smsPartsUsedToday = 89, smsPartsNeeded = 2)
        assertEquals(Decision.Contact(SmsPlan.LIMIT_REACHED, true), Rules.decide(full))
        assertEquals(
            skip(SkipReason.DAILY_LIMIT_REACHED),
            Rules.decide(full.copy(whatsAppAvailable = false)),
        )
        assertEquals(
            Decision.Contact(SmsPlan.SEND, true),
            Rules.decide(base.copy(smsPartsUsedToday = 89, smsPartsNeeded = 1)),
        )
    }

    @Test
    fun turnedOffChannels() {
        assertEquals(
            Decision.Contact(SmsPlan.OFF, true),
            Rules.decide(base.copy(smsEnabled = false, smsPartsUsedToday = 500)),
        )
        val nothing = Rules.decide(base.copy(smsEnabled = false, whatsAppAvailable = false))
        assertEquals(false, (nothing as Decision.Contact).reachesCustomer)
    }
}
