package com.callbacknote.app.rules

import java.time.Instant
import java.time.ZoneId
import java.util.Locale
import org.junit.Assert.assertEquals
import org.junit.Test

class MessageTemplateTest {
    private val zone = ZoneId.of("Asia/Kolkata")
    private val callTime = Instant.parse("2026-03-10T08:35:00Z").toEpochMilli()

    @Test
    fun fillsInNameAndTime() {
        assertEquals(
            "Hello, this is Patil Motors. You called at 2:05 PM.",
            MessageTemplate.render(
                " Hello, this is {business_name}. You called at {time}. ",
                " Patil Motors ",
                callTime,
                zone,
                Locale.US,
            ),
        )
    }

    @Test
    fun timeKeepsTheSmsInTheGsmAlphabet() {
        // The JDK and newer Android write "2:05\u202FPM".
        val text = MessageTemplate.render("Called at {time}", "A", callTime, zone, Locale.US)
        assertEquals(false, SmsLength.count(text).unicode)
        assertEquals("Called at 2:05 PM", text)
    }
}
