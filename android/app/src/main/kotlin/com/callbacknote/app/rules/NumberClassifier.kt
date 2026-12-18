package com.callbacknote.app.rules

import com.callbacknote.app.data.SkipReason
import com.google.i18n.phonenumbers.NumberParseException
import com.google.i18n.phonenumbers.PhoneNumberUtil
import com.google.i18n.phonenumbers.PhoneNumberUtil.PhoneNumberFormat
import com.google.i18n.phonenumbers.PhoneNumberUtil.PhoneNumberType
import com.google.i18n.phonenumbers.ShortNumberInfo

sealed interface NumberCheck {
    /** A number that can receive SMS and WhatsApp, in E.164 form such as +919812345678. */
    data class Messageable(val e164: String) : NumberCheck

    data class NotMessageable(val reason: SkipReason, val e164: String?) : NumberCheck
}

/** Converts dialled numbers to E.164 and keeps out numbers that must never get a message. */
class NumberClassifier(
    private val phoneUtil: PhoneNumberUtil = PhoneNumberUtil.getInstance(),
    private val shortNumbers: ShortNumberInfo = ShortNumberInfo.getInstance(),
) {
    fun check(dialled: String?, defaultCountry: String): NumberCheck {
        val raw = dialled?.trim().orEmpty()
        val digits = raw.filter { it.isDigit() || it == '+' }
        if (digits.length < 3) return NumberCheck.NotMessageable(SkipReason.INVALID_NUMBER, null)

        val number = try {
            phoneUtil.parse(raw, defaultCountry)
        } catch (e: NumberParseException) {
            null
        }
        if (shortNumbers.connectsToEmergencyNumber(raw, defaultCountry) ||
            (number != null && shortNumbers.isValidShortNumberForRegion(number, defaultCountry))
        ) {
            return NumberCheck.NotMessageable(SkipReason.SERVICE_NUMBER, null)
        }
        if (number == null) return NumberCheck.NotMessageable(SkipReason.INVALID_NUMBER, null)
        if (!phoneUtil.isValidNumber(number)) {
            return NumberCheck.NotMessageable(SkipReason.INVALID_NUMBER, null)
        }
        val e164 = phoneUtil.format(number, PhoneNumberFormat.E164)
        return when (phoneUtil.getNumberType(number)) {
            PhoneNumberType.FIXED_LINE -> NumberCheck.NotMessageable(SkipReason.LANDLINE, e164)

            PhoneNumberType.TOLL_FREE,
            PhoneNumberType.PREMIUM_RATE,
            PhoneNumberType.SHARED_COST,
            PhoneNumberType.UAN,
            PhoneNumberType.VOICEMAIL,
            PhoneNumberType.PAGER,
            -> NumberCheck.NotMessageable(SkipReason.SERVICE_NUMBER, e164)

            // FIXED_LINE_OR_MOBILE is used by countries such as the USA that do not separate them.
            else -> NumberCheck.Messageable(e164)
        }
    }

    /** For the number lists: E.164, or null when the number is not valid. */
    fun toE164(dialled: String, defaultCountry: String): String? = try {
        phoneUtil.parse(dialled.trim(), defaultCountry)
            .takeIf(phoneUtil::isValidNumber)
            ?.let { phoneUtil.format(it, PhoneNumberFormat.E164) }
    } catch (e: NumberParseException) {
        null
    }
}
