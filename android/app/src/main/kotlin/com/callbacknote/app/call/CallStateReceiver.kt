package com.callbacknote.app.call

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.telephony.TelephonyManager
import android.util.Log

/**
 * Registered in the manifest, so it also works when the app is closed and after a restart. It only
 * queues the work. Android often sends the same state twice; the worker handles that.
 */
class CallStateReceiver : BroadcastReceiver() {
    private companion object {
        const val TAG = "CallBackNote"
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != TelephonyManager.ACTION_PHONE_STATE_CHANGED) return
        if (intent.getStringExtra(TelephonyManager.EXTRA_STATE) != TelephonyManager.EXTRA_STATE_IDLE) {
            return
        }
        Log.i(TAG, "Call ended, checking the call log")
        CallWorker.enqueue(context)
    }
}
