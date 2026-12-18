package com.callbacknote.app.sms

import com.callbacknote.app.call.PhoneAccountRef
import com.callbacknote.app.data.SimChoice
import com.callbacknote.app.data.SmsFailure

data class SmsRequest(
    val recordId: Long,
    val attempt: Int,
    /** E.164 */
    val number: String,
    val text: String,
    val sim: SimChoice,
    val callAccount: PhoneAccountRef?,
    /** Used by "Send again" so the SMS goes from the same SIM as before. */
    val subscriptionId: Int? = null,
)

sealed interface SmsPreparation {
    data class Ready(val parts: List<String>, val subscriptionId: Int?) : SmsPreparation
    data class Failed(val reason: SmsFailure) : SmsPreparation
}

interface SmsGateway {
    /** Chooses the SIM and splits the text. Sends nothing. */
    fun prepare(request: SmsRequest): SmsPreparation

    /**
     * Hands the SMS to Android. Each part reports back through [SmsResultSink]. Returns a reason
     * when Android refused it at once.
     */
    fun dispatch(request: SmsRequest, ready: SmsPreparation.Ready): SmsFailure?
}

interface SmsResultSink {
    suspend fun onSmsPartResult(recordId: Long, attempt: Int, failure: SmsFailure?)
}
