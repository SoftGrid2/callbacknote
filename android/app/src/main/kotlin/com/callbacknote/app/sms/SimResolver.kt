package com.callbacknote.app.sms

import android.content.ComponentName
import android.content.Context
import android.os.Build
import android.telecom.PhoneAccountHandle
import android.telephony.SubscriptionInfo
import android.telephony.SubscriptionManager
import android.telephony.TelephonyManager
import com.callbacknote.app.call.PhoneAccountRef
import com.callbacknote.app.data.SimChoice

/** Finds the SIM subscription to send from. Needs READ_PHONE_STATE. */
class SimResolver(private val context: Context) {

    /** Null when no usable SIM was found. */
    fun resolve(choice: SimChoice, callAccount: PhoneAccountRef?, previous: Int?): Int? {
        val sims = activeSims()
        if (sims.isEmpty()) return null
        if (previous != null && sims.any { it.subscriptionId == previous }) return previous
        return when (choice) {
            SimChoice.SIM1 -> sims.firstOrNull { it.simSlotIndex == 0 }?.subscriptionId
            SimChoice.SIM2 -> sims.firstOrNull { it.simSlotIndex == 1 }?.subscriptionId
            SimChoice.SAME_AS_CALL -> fromCallAccount(callAccount, sims) ?: defaultSms(sims)
        }
    }

    private fun activeSims(): List<SubscriptionInfo> =
        context.getSystemService(SubscriptionManager::class.java)
            ?.activeSubscriptionInfoList
            .orEmpty()
            .sortedBy { it.simSlotIndex }

    private fun fromCallAccount(account: PhoneAccountRef?, sims: List<SubscriptionInfo>): Int? {
        val id = account?.id?.takeIf { it.isNotBlank() } ?: return null
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val component = account.componentName?.let(ComponentName::unflattenFromString)
            if (component != null) {
                val subId = runCatching {
                    context.getSystemService(TelephonyManager::class.java)
                        ?.getSubscriptionId(PhoneAccountHandle(component, id))
                }.getOrNull()
                if (subId != null && sims.any { it.subscriptionId == subId }) return subId
            }
        }
        // Older phones store the subscription ID or the SIM serial number as the account ID.
        return sims.firstOrNull { sim ->
            sim.subscriptionId.toString() == id ||
                runCatching { sim.iccId }.getOrNull()?.takeIf { it.isNotBlank() }
                    ?.let { id.startsWith(it) } == true
        }?.subscriptionId
    }

    private fun defaultSms(sims: List<SubscriptionInfo>): Int {
        val default = SubscriptionManager.getDefaultSmsSubscriptionId()
        return sims.firstOrNull { it.subscriptionId == default }?.subscriptionId
            ?: sims.first().subscriptionId
    }
}
