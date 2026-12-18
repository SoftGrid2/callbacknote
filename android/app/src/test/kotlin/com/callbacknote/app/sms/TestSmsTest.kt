package com.callbacknote.app.sms

import com.callbacknote.app.call.FakeSms
import com.callbacknote.app.data.SimChoice
import com.callbacknote.app.data.SmsFailure
import kotlinx.coroutines.async
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class TestSmsTest {
    private val sms = FakeSms()
    private val counted = mutableListOf<Int>()
    private val test = TestSms(sms, timeoutMillis = 60_000) { counted += it }
    private val long = "a".repeat(200)

    @Test
    fun sentOnlyWhenEveryPartIsSent() = runTest {
        val result = async { test.send("+919812345678", long, SimChoice.SIM1) }
        runCurrent()
        val id = sms.dispatched.single().recordId
        assertTrue(TestSms.isTest(id))
        test.onSmsPartResult(id, 1, null)
        runCurrent()
        assertTrue(result.isActive)
        test.onSmsPartResult(id, 1, null)
        assertEquals(TestSmsOutcome.Sent, result.await())
        assertEquals(listOf(2), counted)
    }

    @Test
    fun firstFailedPartGivesTheReason() = runTest {
        val result = async { test.send("+919812345678", long, SimChoice.SIM1) }
        runCurrent()
        val id = sms.dispatched.single().recordId
        test.onSmsPartResult(id, 1, null)
        test.onSmsPartResult(id, 1, SmsFailure.NO_BALANCE_OR_REJECTED)
        assertEquals(TestSmsOutcome.Failed(SmsFailure.NO_BALANCE_OR_REJECTED), result.await())
    }

    @Test
    fun noResultAfterTheTimeout() = runTest {
        val result = async { test.send("+919812345678", "Hello", SimChoice.SIM1) }
        advanceTimeBy(60_001)
        assertEquals(TestSmsOutcome.NoResult, result.await())
        // A late result is ignored.
        test.onSmsPartResult(sms.dispatched.single().recordId, 1, null)
    }

    @Test
    fun failsBeforeSendingWithoutPermission() = runTest {
        sms.prepareFailure = SmsFailure.PERMISSION_MISSING
        assertEquals(
            TestSmsOutcome.Failed(SmsFailure.PERMISSION_MISSING),
            test.send("+919812345678", "Hello", SimChoice.SIM1),
        )
        assertTrue(sms.dispatched.isEmpty())
        assertTrue(counted.isEmpty())
    }
}
