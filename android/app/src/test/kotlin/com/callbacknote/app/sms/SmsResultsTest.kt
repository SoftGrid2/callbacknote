package com.callbacknote.app.sms

import android.app.Activity
import android.telephony.SmsManager
import com.callbacknote.app.data.SmsFailure
import org.junit.Assert.assertEquals
import org.junit.Test

class SmsResultsTest {
    @Test
    fun readableReasons() {
        assertEquals(null, SmsResults.failureFor(Activity.RESULT_OK, airplaneModeOn = false))
        assertEquals(
            SmsFailure.NO_SIGNAL,
            SmsResults.failureFor(SmsManager.RESULT_ERROR_NO_SERVICE, false),
        )
        assertEquals(
            SmsFailure.NO_BALANCE_OR_REJECTED,
            SmsResults.failureFor(SmsManager.RESULT_ERROR_GENERIC_FAILURE, false),
        )
        assertEquals(
            SmsFailure.BLOCKED_BY_ANDROID,
            SmsResults.failureFor(SmsManager.RESULT_ERROR_LIMIT_EXCEEDED, false),
        )
        assertEquals(SmsFailure.UNKNOWN, SmsResults.failureFor(9999, false))
    }

    @Test
    fun airplaneModeExplainsAnyFailure() {
        assertEquals(
            SmsFailure.AIRPLANE_MODE,
            SmsResults.failureFor(SmsManager.RESULT_ERROR_RADIO_OFF, airplaneModeOn = true),
        )
        assertEquals(null, SmsResults.failureFor(Activity.RESULT_OK, airplaneModeOn = true))
    }
}
