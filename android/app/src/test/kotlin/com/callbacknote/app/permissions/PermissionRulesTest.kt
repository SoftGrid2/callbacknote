package com.callbacknote.app.permissions

import org.junit.Assert.assertEquals
import org.junit.Test

class PermissionRulesTest {
    private fun state(
        granted: Boolean = false,
        asked: Boolean = true,
        rationale: Boolean = false,
        restricted: Boolean = false,
    ) = PermissionRules.state(granted, asked, rationale, restricted)

    @Test
    fun grantedWins() = assertEquals(PermissionState.GRANTED, state(granted = true, restricted = true))

    @Test
    fun neverAskedCanStillBeAsked() = assertEquals(PermissionState.DENIED, state(asked = false))

    @Test
    fun deniedOnceCanBeAskedAgain() = assertEquals(PermissionState.DENIED, state(rationale = true))

    @Test
    fun deniedForGoodNeedsSettings() =
        assertEquals(PermissionState.PERMANENTLY_DENIED, state())

    @Test
    fun appsFromApkFilesNeedRestrictedSettings() =
        assertEquals(PermissionState.RESTRICTED, state(restricted = true))
}
