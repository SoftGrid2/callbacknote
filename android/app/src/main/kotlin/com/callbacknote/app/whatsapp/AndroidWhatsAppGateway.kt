package com.callbacknote.app.whatsapp

import android.app.KeyguardManager
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.PowerManager
import android.provider.Settings
import android.util.Log
import com.callbacknote.app.data.WhatsAppApp

class AndroidWhatsAppGateway(private val context: Context) : WhatsAppGateway {

    override fun isInstalled(app: WhatsAppApp): Boolean = try {
        context.packageManager.getPackageInfo(WhatsAppLinks.packageName(app), 0)
        true
    } catch (e: PackageManager.NameNotFoundException) {
        false
    }

    override fun showUnanswered(chat: WhatsAppChat, openNow: Boolean) {
        val open = OpenWhatsAppActivity.intent(context, chat)
        val tap = PendingIntent.getActivity(
            context,
            0,
            open,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        // Always posted, so the chat can still be opened if Android blocks the automatic opening.
        val notifications = context.getSystemService(NotificationManager::class.java)
        if (notifications.areNotificationsEnabled()) {
            notifications.notify(
                Notifications.UNANSWERED_TAG,
                chat.recordId.toInt(),
                Notifications.unanswered(context, chat.title, tap),
            )
        }
        if (openNow && canOpenNow()) {
            try {
                context.startActivity(open.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
            } catch (e: RuntimeException) {
                Log.w(TAG, "Android did not allow opening WhatsApp automatically", e)
            }
        }
    }

    /** Display over other apps is allowed, the screen is on and the phone is unlocked. */
    private fun canOpenNow(): Boolean =
        Settings.canDrawOverlays(context) &&
            context.getSystemService(PowerManager::class.java).isInteractive &&
            !context.getSystemService(KeyguardManager::class.java).isKeyguardLocked

    private companion object {
        const val TAG = "WhatsAppGateway"
    }
}
