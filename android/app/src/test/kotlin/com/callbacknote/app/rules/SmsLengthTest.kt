package com.callbacknote.app.rules

import org.junit.Assert.assertEquals
import org.junit.Test

class SmsLengthTest {
    @Test
    fun englishUses160And153() {
        assertEquals(SmsLength.Count(160, 1, false), SmsLength.count("a".repeat(160)))
        assertEquals(SmsLength.Count(161, 2, false), SmsLength.count("a".repeat(161)))
        assertEquals(3, SmsLength.count("a".repeat(307)).parts)
    }

    @Test
    fun someSymbolsTakeTwoCharacters() {
        assertEquals(SmsLength.Count(2, 1, false), SmsLength.count("€"))
        assertEquals(2, SmsLength.count("[" + "a".repeat(159)).parts)
    }

    @Test
    fun marathiHindiAndEmojiUse70And67() {
        assertEquals(SmsLength.Count(70, 1, true), SmsLength.count("न".repeat(70)))
        assertEquals(2, SmsLength.count("न".repeat(71)).parts)
        assertEquals(3, SmsLength.count("a".repeat(135) + "🙂").parts)
        assertEquals(SmsLength.Count(2, 1, true), SmsLength.count("🙂"))
    }

    @Test
    fun defaultMessageIsOneSms() {
        val text = MessageTemplate.render(
            "Hello, this is {business_name}. I tried to call you but could not reach you. " +
                "Please call back when you are free.",
            "Patil Motors",
            0,
        )
        assertEquals(1, SmsLength.count(text).parts)
    }

    @Test
    fun emptyTextHasNoParts() = assertEquals(0, SmsLength.count("").parts)
}
