package com.callbacknote.app.call

import android.content.Context
import android.util.Log
import androidx.work.CoroutineWorker
import androidx.work.ExistingWorkPolicy
import androidx.work.ForegroundInfo
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.OutOfQuotaPolicy
import androidx.work.WorkManager
import androidx.work.WorkerParameters
import com.callbacknote.app.CallBackNoteApp
import com.callbacknote.app.whatsapp.Notifications

class CallWorker(context: Context, params: WorkerParameters) : CoroutineWorker(context, params) {

    override suspend fun doWork(): Result {
        try {
            (applicationContext as CallBackNoteApp).callProcessor.processNewCalls()
        } catch (e: SecurityException) {
            // A permission was taken away. Home shows how to fix it; retrying would not help.
            Log.w(TAG, "Missing permission", e)
        }
        return Result.success()
    }

    /** Only used on Android 11 and older, where expedited work runs as a foreground service. */
    override suspend fun getForegroundInfo() =
        ForegroundInfo(Notifications.WORK_NOTIFICATION_ID, Notifications.working(applicationContext))

    companion object {
        private const val TAG = "CallWorker"
        private const val UNIQUE_NAME = "process-ended-calls"

        fun enqueue(context: Context) {
            val request = OneTimeWorkRequestBuilder<CallWorker>()
                .setExpedited(OutOfQuotaPolicy.RUN_AS_NON_EXPEDITED_WORK_REQUEST)
                .build()
            // One after another, never in parallel.
            WorkManager.getInstance(context)
                .enqueueUniqueWork(UNIQUE_NAME, ExistingWorkPolicy.APPEND_OR_REPLACE, request)
        }
    }
}
