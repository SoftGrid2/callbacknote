package com.callbacknote.app.permissions

import android.Manifest
import android.app.Activity
import android.app.NotificationManager
import android.content.Context
import android.content.pm.PackageInstaller
import android.content.pm.PackageManager
import android.os.Build
import android.provider.Settings
import com.callbacknote.app.data.SettingsStore

enum class AppPermission { PHONE, CALL_LOG, SMS, NOTIFICATIONS, OVERLAY }

/** Reads and explains the state of every permission the app uses. */
class AppPermissions(private val context: Context, private val settings: SettingsStore) {

    /** The Android permission behind a runtime permission, or null when there is none to ask. */
    fun androidName(permission: AppPermission): String? = when (permission) {
        AppPermission.PHONE -> Manifest.permission.READ_PHONE_STATE
        AppPermission.CALL_LOG -> Manifest.permission.READ_CALL_LOG
        AppPermission.SMS -> Manifest.permission.SEND_SMS
        AppPermission.NOTIFICATIONS ->
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                Manifest.permission.POST_NOTIFICATIONS
            } else {
                null
            }
        AppPermission.OVERLAY -> null
    }

    suspend fun states(activity: Activity?): Map<AppPermission, PermissionState> {
        val asked = settings.askedPermissions()
        return AppPermission.entries.associateWith { permission ->
            when (permission) {
                AppPermission.OVERLAY ->
                    if (Settings.canDrawOverlays(context)) {
                        PermissionState.GRANTED
                    } else {
                        PermissionState.DENIED
                    }

                AppPermission.NOTIFICATIONS -> {
                    val enabled = context.getSystemService(NotificationManager::class.java)
                        .areNotificationsEnabled()
                    val name = androidName(permission)
                    when {
                        enabled -> PermissionState.GRANTED
                        // Before Android 13 notifications can only be turned on in Settings.
                        name == null -> PermissionState.PERMANENTLY_DENIED
                        else -> runtimeState(permission, name, asked, activity)
                    }
                }

                else -> runtimeState(permission, androidName(permission)!!, asked, activity)
            }
        }
    }

    private fun runtimeState(
        permission: AppPermission,
        name: String,
        asked: Set<String>,
        activity: Activity?,
    ) = PermissionRules.state(
        granted = isGranted(name),
        askedBefore = name in asked,
        showRationale = activity?.shouldShowRequestPermissionRationale(name) == true,
        mayBeRestricted = (permission == AppPermission.SMS || permission == AppPermission.CALL_LOG) &&
            installedFromFile(),
    )

    fun isGranted(name: String) =
        context.checkSelfPermission(name) == PackageManager.PERMISSION_GRANTED

    /**
     * True for an APK installed from a file or a download. Android 13 and newer can hold back
     * sensitive permissions for such apps until "Allow restricted settings" is used.
     */
    fun installedFromFile(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return false
        val source = try {
            context.packageManager.getInstallSourceInfo(context.packageName).packageSource
        } catch (e: PackageManager.NameNotFoundException) {
            return false
        }
        return source == PackageInstaller.PACKAGE_SOURCE_LOCAL_FILE ||
            source == PackageInstaller.PACKAGE_SOURCE_DOWNLOADED_FILE
    }
}
