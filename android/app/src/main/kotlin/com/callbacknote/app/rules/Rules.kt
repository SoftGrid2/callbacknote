package com.callbacknote.app.rules

import com.callbacknote.app.data.SendingMode
import com.callbacknote.app.data.SkipReason

data class RuleInput(
    val number: NumberCheck,
    val sendingMode: SendingMode,
    val isBlocked: Boolean,
    val isCustomer: Boolean,
    val contactedToday: Boolean,
    val smsEnabled: Boolean,
    /** WhatsApp is turned on and the selected WhatsApp is installed. */
    val whatsAppAvailable: Boolean,
    val smsPartsUsedToday: Int,
    val smsPartsNeeded: Int,
    val dailySmsLimit: Int,
)

enum class SmsPlan { OFF, SEND, LIMIT_REACHED }

sealed interface Decision {
    data class Skip(val reason: SkipReason) : Decision

    data class Contact(val sms: SmsPlan, val whatsApp: Boolean) : Decision {
        /** True when something will reach the customer, which uses up today's one message. */
        val reachesCustomer get() = sms == SmsPlan.SEND || whatsApp
    }
}

/** The rules from the specification, in the specified order. The automation is already on. */
object Rules {
    fun decide(input: RuleInput): Decision {
        val number = input.number
        if (number is NumberCheck.NotMessageable) return Decision.Skip(number.reason)

        // A blocked number is never contacted, in either mode.
        if (input.isBlocked) return Decision.Skip(SkipReason.BLOCKED)
        if (input.sendingMode == SendingMode.ONLY_CUSTOMERS && !input.isCustomer) {
            return Decision.Skip(SkipReason.NOT_CUSTOMER)
        }

        if (input.contactedToday) return Decision.Skip(SkipReason.ALREADY_MESSAGED_TODAY)

        val sms = when {
            !input.smsEnabled -> SmsPlan.OFF
            input.smsPartsUsedToday + input.smsPartsNeeded > input.dailySmsLimit ->
                SmsPlan.LIMIT_REACHED
            else -> SmsPlan.SEND
        }
        if (sms == SmsPlan.LIMIT_REACHED && !input.whatsAppAvailable) {
            return Decision.Skip(SkipReason.DAILY_LIMIT_REACHED)
        }
        return Decision.Contact(sms, input.whatsAppAvailable)
    }
}
