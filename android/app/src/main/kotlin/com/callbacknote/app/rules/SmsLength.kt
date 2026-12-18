package com.callbacknote.app.rules

/**
 * Counts SMS parts the way the network does. Text that fits the GSM 7-bit alphabet uses 160
 * characters per SMS (153 per part when split). Anything else, such as Marathi, Hindi or emoji,
 * uses 70 (67 per part). The Flutter counter uses the same rules.
 */
object SmsLength {
    private const val BASIC =
        "@£\$¥èéùìòÇ\nØø\rÅåΔ_ΦΓΛΩΠΨΣΘΞ\u001BÆæßÉ !\"#¤%&'()*+,-./0123456789:;<=>?" +
            "¡ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÑÜ§¿abcdefghijklmnopqrstuvwxyzäöñüà"
    private const val EXTENDED = "^{}\\[~]|€\u000C"

    data class Count(val units: Int, val parts: Int, val unicode: Boolean)

    fun count(text: String): Count {
        var units = 0
        for (char in text) {
            units += when {
                BASIC.indexOf(char) >= 0 -> 1
                EXTENDED.indexOf(char) >= 0 -> 2
                else -> return unicodeCount(text)
            }
        }
        return Count(units, parts(units, single = 160, multi = 153), unicode = false)
    }

    /** UTF-16 code units, so an emoji counts as two, as on the network. */
    private fun unicodeCount(text: String): Count =
        Count(text.length, parts(text.length, single = 70, multi = 67), unicode = true)

    private fun parts(units: Int, single: Int, multi: Int) = when {
        units == 0 -> 0
        units <= single -> 1
        else -> (units + multi - 1) / multi
    }
}
