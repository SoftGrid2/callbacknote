package com.callbacknote.app.rules

import java.time.Instant
import java.time.ZoneId
import java.time.format.DateTimeFormatter
import java.time.format.FormatStyle
import java.util.Locale

object MessageTemplate {
    const val BUSINESS_NAME = "{business_name}"
    const val TIME = "{time}"

    fun render(
        template: String,
        businessName: String,
        callTimeMillis: Long,
        zone: ZoneId = ZoneId.systemDefault(),
        locale: Locale = Locale.getDefault(),
    ): String {
        val time = formatTime(callTimeMillis, zone, locale)
        return template.replace(BUSINESS_NAME, businessName.trim()).replace(TIME, time).trim()
    }

    /**
     * How {time} appears in a message. Newer Android versions put a narrow no-break space before
     * AM and PM. It is not in the GSM alphabet, so it would make every SMS a Unicode SMS of 70
     * characters. A normal space looks the same.
     */
    fun formatTime(
        millis: Long,
        zone: ZoneId = ZoneId.systemDefault(),
        locale: Locale = Locale.getDefault(),
    ): String = DateTimeFormatter.ofLocalizedTime(FormatStyle.SHORT)
        .withLocale(locale)
        .format(Instant.ofEpochMilli(millis).atZone(zone))
        .replace(SPECIAL_SPACES, " ")

    private val SPECIAL_SPACES = Regex("[\\u00A0\\u2007\\u202F]")
}
