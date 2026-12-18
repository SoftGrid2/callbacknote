package com.callbacknote.app.sms

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import com.callbacknote.app.CallBackNoteApp
import kotlinx.coroutines.launch

/** Receives the result of each SMS part. Not exported, so only Android can call it. */
class SmsSentReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val segments = intent.data?.pathSegments ?: return
        val recordId = segments.getOrNull(0)?.toLongOrNull() ?: return
        val attempt = segments.getOrNull(1)?.toIntOrNull() ?: return
        val failure = SmsResults.failureFor(
            resultCode,
            AndroidSmsGateway.airplaneModeOn(context),
        )
        val app = context.applicationContext as CallBackNoteApp
        val pending = goAsync()
        app.scope.launch {
            try {
                val sink = if (TestSms.isTest(recordId)) app.testSms else app.callProcessor
                sink.onSmsPartResult(recordId, attempt, failure)
            } finally {
                pending.finish()
            }
        }
    }
}
