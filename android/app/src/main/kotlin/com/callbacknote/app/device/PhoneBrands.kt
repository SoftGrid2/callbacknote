package com.callbacknote.app.device

import android.content.ActivityNotFoundException
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings

/** Brands whose own battery saver often stops apps that run in the background. */
enum class PhoneBrand { XIAOMI, VIVO, OPPO, REALME, ONEPLUS, OTHER }

enum class OpenedPage { AUTOSTART, APP_INFO, NONE }

object PhoneBrands {
    fun of(manufacturer: String, brand: String): PhoneBrand {
        val names = "$manufacturer $brand".lowercase()
        return when {
            listOf("xiaomi", "redmi", "poco").any(names::contains) -> PhoneBrand.XIAOMI
            listOf("vivo", "iqoo").any(names::contains) -> PhoneBrand.VIVO
            "realme" in names -> PhoneBrand.REALME
            "oneplus" in names -> PhoneBrand.ONEPLUS
            "oppo" in names -> PhoneBrand.OPPO
            else -> PhoneBrand.OTHER
        }
    }

    fun current(): PhoneBrand = of(Build.MANUFACTURER.orEmpty(), Build.BRAND.orEmpty())

    /** Known autostart pages, newest first. They are not public and differ between versions. */
    fun autostartPages(brand: PhoneBrand): List<ComponentName> = when (brand) {
        PhoneBrand.XIAOMI -> listOf(
            ComponentName(
                "com.miui.securitycenter",
                "com.miui.permcenter.autostart.AutoStartManagementActivity",
            ),
        )
        PhoneBrand.VIVO -> listOf(
            ComponentName(
                "com.vivo.permissionmanager",
                "com.vivo.permissionmanager.activity.BgStartUpManagerActivity",
            ),
            ComponentName("com.iqoo.secure", "com.iqoo.secure.ui.phoneoptimize.BgStartUpManager"),
            ComponentName(
                "com.iqoo.secure",
                "com.iqoo.secure.ui.phoneoptimize.AddWhiteListActivity",
            ),
        )
        PhoneBrand.OPPO, PhoneBrand.REALME -> listOf(
            ComponentName(
                "com.coloros.safecenter",
                "com.coloros.safecenter.permission.startup.StartupAppListActivity",
            ),
            ComponentName(
                "com.coloros.safecenter",
                "com.coloros.safecenter.startupapp.StartupAppListActivity",
            ),
            ComponentName(
                "com.oppo.safe",
                "com.oppo.safe.permission.startup.StartupAppListActivity",
            ),
        )
        PhoneBrand.ONEPLUS -> listOf(
            ComponentName(
                "com.oneplus.security",
                "com.oneplus.security.chainlaunch.view.ChainLaunchAppListActivity",
            ),
        )
        PhoneBrand.OTHER -> emptyList()
    }

    /** Opens the brand's autostart page, or else App info. Never throws. */
    fun openBatterySettings(context: Context): OpenedPage {
        for (page in autostartPages(current())) {
            if (tryStart(context, Intent().setComponent(page))) return OpenedPage.AUTOSTART
        }
        return if (tryStart(context, appInfoIntent(context))) OpenedPage.APP_INFO else OpenedPage.NONE
    }

    fun appInfoIntent(context: Context) =
        Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
            .setData(Uri.fromParts("package", context.packageName, null))

    /** Starts the page if this phone has it and lets the app open it. */
    fun tryStart(context: Context, intent: Intent): Boolean = try {
        context.startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        true
    } catch (e: ActivityNotFoundException) {
        false
    } catch (e: SecurityException) {
        false
    } catch (e: IllegalArgumentException) {
        false
    }
}
