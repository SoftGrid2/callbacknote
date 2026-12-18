package com.callbacknote.app.sms

import android.Manifest
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.telephony.SmsManager
import com.callbacknote.app.data.SmsFailure

class AndroidSmsGateway(
    private val context: Context,
    private val sims: SimResolver = SimResolver(context),
) : SmsGateway {

    override fun prepare(request: SmsRequest): SmsPreparation {
        if (!granted(Manifest.permission.SEND_SMS) || !granted(Manifest.permission.READ_PHONE_STATE)) {
            return SmsPreparation.Failed(SmsFailure.PERMISSION_MISSING)
        }
        if (airplaneModeOn(context)) return SmsPreparation.Failed(SmsFailure.AIRPLANE_MODE)
        val subscriptionId = try {
            sims.resolve(request.sim, request.callAccount, request.subscriptionId)
        } catch (e: SecurityException) {
            return SmsPreparation.Failed(SmsFailure.PERMISSION_MISSING)
        } ?: return SmsPreparation.Failed(SmsFailure.NO_SIM)
        val parts = managerFor(subscriptionId).divideMessage(request.text)
        if (parts.isEmpty()) return SmsPreparation.Failed(SmsFailure.UNKNOWN)
        return SmsPreparation.Ready(parts, subscriptionId)
    }

    override fun dispatch(request: SmsRequest, ready: SmsPreparation.Ready): SmsFailure? {
        val sentIntents = ArrayList(ready.parts.indices.map { sentIntent(request, it) })
        return try {
            managerFor(ready.subscriptionId).sendMultipartTextMessage(
                request.number,
                null,
                ArrayList(ready.parts),
                sentIntents,
                null,
            )
            null
        } catch (e: SecurityException) {
            SmsFailure.PERMISSION_MISSING
        } catch (e: IllegalArgumentException) {
            SmsFailure.UNKNOWN
        }
    }

    /** Each part gets its own intent; the URI keeps them apart. */
    private fun sentIntent(request: SmsRequest, part: Int): PendingIntent {
        val intent = Intent(context, SmsSentReceiver::class.java)
            .setData(Uri.parse("callbacknote://sms/${request.recordId}/${request.attempt}/$part"))
        return PendingIntent.getBroadcast(context, 0, intent, PendingIntent.FLAG_IMMUTABLE)
    }

    private fun managerFor(subscriptionId: Int?): SmsManager {
        val base = context.getSystemService(SmsManager::class.java)
        return when {
            subscriptionId == null -> base
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.S ->
                base.createForSubscriptionId(subscriptionId)
            else -> @Suppress("DEPRECATION") SmsManager.getSmsManagerForSubscriptionId(subscriptionId)
        }
    }

    private fun granted(permission: String) =
        context.checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED

    companion object {
        fun airplaneModeOn(context: Context) =
            Settings.Global.getInt(context.contentResolver, Settings.Global.AIRPLANE_MODE_ON, 0) != 0
    }
}
