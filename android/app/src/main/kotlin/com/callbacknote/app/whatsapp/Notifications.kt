package com.callbacknote.app.whatsapp

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import com.callbacknote.app.R

object Notifications {
    private const val UNANSWERED_CHANNEL = "unanswered_calls"
    private const val WORK_CHANNEL = "background_work"
    const val UNANSWERED_TAG = "unanswered"
    const val WORK_NOTIFICATION_ID = 1

    fun createChannels(context: Context) {
        val manager = context.getSystemService(NotificationManager::class.java)
        manager.createNotificationChannels(
            listOf(
                NotificationChannel(
                    UNANSWERED_CHANNEL,
                    context.getString(R.string.channel_unanswered),
                    NotificationManager.IMPORTANCE_HIGH,
                ).apply { description = context.getString(R.string.channel_unanswered_description) },
                NotificationChannel(
                    WORK_CHANNEL,
                    context.getString(R.string.channel_work),
                    NotificationManager.IMPORTANCE_MIN,
                ).apply { description = context.getString(R.string.channel_work_description) },
            ),
        )
    }

    fun unanswered(context: Context, title: String, open: PendingIntent): Notification =
        NotificationCompat.Builder(context, UNANSWERED_CHANNEL)
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(ContextCompat.getColor(context, R.color.notification_accent))
            .setContentTitle(context.getString(R.string.notification_did_not_answer, title))
            .setContentText(context.getString(R.string.notification_tap_to_send))
            .setCategory(NotificationCompat.CATEGORY_REMINDER)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setContentIntent(open)
            .setAutoCancel(true)
            .build()

    fun working(context: Context): Notification =
        NotificationCompat.Builder(context, WORK_CHANNEL)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(context.getString(R.string.notification_checking_call))
            .setPriority(NotificationCompat.PRIORITY_MIN)
            .setSilent(true)
            .build()
}
