package com.callbacknote.app.sms

import com.callbacknote.app.data.SimChoice
import com.callbacknote.app.data.SmsFailure
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.atomic.AtomicInteger
import java.util.concurrent.atomic.AtomicLong
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.withTimeoutOrNull

sealed interface TestSmsOutcome {
    data object Sent : TestSmsOutcome
    data class Failed(val reason: SmsFailure) : TestSmsOutcome
    /** Android did not report every part in time. The SMS may still arrive. */
    data object NoResult : TestSmsOutcome
}

/**
 * Sends one test SMS and waits for Android's result for each part. A test SMS is not saved in
 * History. Its results use negative IDs, so they never touch a call record.
 */
class TestSms(
    private val sms: SmsGateway,
    private val timeoutMillis: Long = 60_000,
    /** Gets the number of parts handed to Android, for the daily count. */
    private val onDispatched: suspend (parts: Int) -> Unit,
) : SmsResultSink {
    private class Pending(val parts: Int) {
        val sent = AtomicInteger(0)
        val result = CompletableDeferred<SmsFailure?>()
    }

    private val pending = ConcurrentHashMap<Long, Pending>()
    private val lastId = AtomicLong(0)

    suspend fun send(number: String, text: String, sim: SimChoice): TestSmsOutcome {
        val id = -lastId.incrementAndGet()
        val request = SmsRequest(id, 1, number, text, sim, callAccount = null)
        val ready = when (val prepared = sms.prepare(request)) {
            is SmsPreparation.Failed -> return TestSmsOutcome.Failed(prepared.reason)
            is SmsPreparation.Ready -> prepared
        }
        val waiting = Pending(ready.parts.size)
        pending[id] = waiting
        try {
            sms.dispatch(request, ready)?.let { return TestSmsOutcome.Failed(it) }
            onDispatched(ready.parts.size)
            val failure = withTimeoutOrNull(timeoutMillis) { waiting.result.await() }
            return when {
                !waiting.result.isCompleted -> TestSmsOutcome.NoResult
                failure == null -> TestSmsOutcome.Sent
                else -> TestSmsOutcome.Failed(failure)
            }
        } finally {
            pending.remove(id)
        }
    }

    override suspend fun onSmsPartResult(recordId: Long, attempt: Int, failure: SmsFailure?) {
        val waiting = pending[recordId] ?: return
        when {
            failure != null -> waiting.result.complete(failure)
            waiting.sent.incrementAndGet() >= waiting.parts -> waiting.result.complete(null)
        }
    }

    companion object {
        fun isTest(recordId: Long) = recordId < 0
    }
}
