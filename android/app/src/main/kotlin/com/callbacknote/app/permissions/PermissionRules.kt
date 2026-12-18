package com.callbacknote.app.permissions

enum class PermissionState { GRANTED, DENIED, PERMANENTLY_DENIED, RESTRICTED }

object PermissionRules {
    /**
     * Android does not say directly that a permission is blocked for good. After the app has asked
     * once, a denied permission without a rationale can only be changed in Settings. For SMS and the
     * call log, an app installed from an APK file may instead be blocked by "restricted settings".
     */
    fun state(
        granted: Boolean,
        askedBefore: Boolean,
        showRationale: Boolean,
        mayBeRestricted: Boolean,
    ): PermissionState = when {
        granted -> PermissionState.GRANTED
        !askedBefore || showRationale -> PermissionState.DENIED
        mayBeRestricted -> PermissionState.RESTRICTED
        else -> PermissionState.PERMANENTLY_DENIED
    }
}
