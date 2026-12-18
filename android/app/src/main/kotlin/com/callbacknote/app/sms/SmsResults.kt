package com.callbacknote.app.sms

import android.app.Activity
import android.telephony.SmsManager
import com.callbacknote.app.data.SmsFailure

object SmsResults {
    /** Null means the part was sent. */
    fun failureFor(resultCode: Int, airplaneModeOn: Boolean): SmsFailure? {
        if (resultCode == Activity.RESULT_OK) return null
        if (airplaneModeOn) return SmsFailure.AIRPLANE_MODE
        return when (resultCode) {
            SmsManager.RESULT_ERROR_RADIO_OFF,
            SmsManager.RESULT_ERROR_NO_SERVICE,
            SmsManager.RESULT_RADIO_NOT_AVAILABLE,
            SmsManager.RESULT_NETWORK_ERROR,
            SmsManager.RESULT_RIL_RADIO_NOT_AVAILABLE,
            SmsManager.RESULT_RIL_NETWORK_ERR,
            SmsManager.RESULT_RIL_NETWORK_NOT_READY,
            -> SmsFailure.NO_SIGNAL

            SmsManager.RESULT_ERROR_GENERIC_FAILURE,
            SmsManager.RESULT_NETWORK_REJECT,
            SmsManager.RESULT_RIL_NETWORK_REJECT,
            SmsManager.RESULT_ERROR_FDN_CHECK_FAILURE,
            SmsManager.RESULT_RIL_SMS_SEND_FAIL_RETRY,
            SmsManager.RESULT_SMS_SEND_RETRY_FAILED,
            SmsManager.RESULT_OPERATION_NOT_ALLOWED,
            SmsManager.RESULT_RIL_OPERATION_NOT_ALLOWED,
            -> SmsFailure.NO_BALANCE_OR_REJECTED

            SmsManager.RESULT_ERROR_LIMIT_EXCEEDED,
            SmsManager.RESULT_ERROR_SHORT_CODE_NOT_ALLOWED,
            SmsManager.RESULT_ERROR_SHORT_CODE_NEVER_ALLOWED,
            -> SmsFailure.BLOCKED_BY_ANDROID

            SmsManager.RESULT_RIL_SIM_ABSENT -> SmsFailure.NO_SIM

            else -> SmsFailure.UNKNOWN
        }
    }
}
