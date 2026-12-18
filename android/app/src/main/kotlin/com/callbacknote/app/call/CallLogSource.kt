package com.callbacknote.app.call

/** Identifies the SIM a call used, as stored in the call log. */
data class PhoneAccountRef(val componentName: String?, val id: String?)

data class CallLogEntry(
    val id: Long,
    val number: String?,
    val outgoing: Boolean,
    val durationSeconds: Long,
    val dateMillis: Long,
    val cachedName: String?,
    val account: PhoneAccountRef?,
) {
    /**
     * The only reliable sign that nobody picked up. Do not use OFFHOOK for this: it starts as soon
     * as the number is dialled.
     */
    val isUnansweredOutgoing get() = outgoing && durationSeconds == 0L
}

interface CallLogSource {
    /** Throws SecurityException without the call log permission. */
    suspend fun newestId(): Long?

    /** Oldest first. Throws SecurityException without the call log permission. */
    suspend fun entriesAfter(id: Long): List<CallLogEntry>
}
