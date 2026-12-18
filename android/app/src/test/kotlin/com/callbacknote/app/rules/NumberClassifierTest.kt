package com.callbacknote.app.rules

import com.callbacknote.app.data.SkipReason
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class NumberClassifierTest {
    private val numbers = NumberClassifier()

    private fun check(number: String?, country: String = "IN") = numbers.check(number, country)

    @Test
    fun indianMobileNumbersBecomeE164() {
        for (dialled in listOf("9812345678", "09812345678", "+91 98123 45678", "0091 98123-45678")) {
            assertEquals(dialled, NumberCheck.Messageable("+919812345678"), check(dialled))
        }
    }

    @Test
    fun theDefaultCountryIsUsedForLocalNumbers() {
        assertEquals(NumberCheck.Messageable("+16502530000"), check("650-253-0000", "US"))
        // A number with its own country code keeps it.
        assertEquals(NumberCheck.Messageable("+919812345678"), check("+919812345678", "US"))
    }

    @Test
    fun emergencyAndShortCodesAreServiceNumbers() {
        for (dialled in listOf("112", "100", "108", "121")) {
            assertEquals(dialled, SkipReason.SERVICE_NUMBER, reason(check(dialled)))
        }
    }

    @Test
    fun tollFreeIsNotMessaged() {
        assertTrue(check("1800 180 1111") is NumberCheck.NotMessageable)
    }

    @Test
    fun landlinesAreSkipped() {
        assertEquals(SkipReason.LANDLINE, reason(check("020 2612 3456")))
        assertEquals(SkipReason.LANDLINE, reason(check("+91 22 2266 4000")))
    }

    @Test
    fun brokenNumbersAreInvalid() {
        for (dialled in listOf(null, "", "  ", "12", "98123", "abcdefghij")) {
            assertEquals("$dialled", SkipReason.INVALID_NUMBER, reason(check(dialled)))
        }
    }

    @Test
    fun listNumbersAreNormalised() {
        assertEquals("+919812345678", numbers.toE164("098123 45678", "IN"))
        assertEquals(null, numbers.toE164("12", "IN"))
    }

    private fun reason(check: NumberCheck) = (check as NumberCheck.NotMessageable).reason
}
