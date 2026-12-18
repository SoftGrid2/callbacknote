package com.callbacknote.app

import com.callbacknote.app.bridge.DataChangeStream
import com.callbacknote.app.bridge.DataChangesStreamHandler
import com.callbacknote.app.bridge.NativeApi
import com.callbacknote.app.bridge.NativeApiImpl
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel

class MainActivity : FlutterActivity() {
    private var bridgeScope: CoroutineScope? = null
    private var pendingRequest: CompletableDeferred<Unit>? = null
    private var pendingDocument: CompletableDeferred<Uri?>? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val app = application as CallBackNoteApp
        val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
        bridgeScope = scope
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        NativeApi.setUp(messenger, NativeApiImpl(this, scope))
        DataChangesStreamHandler.register(
            messenger,
            DataChangeStream(app.database, app.settings, scope),
        )
    }

    /** Shows the Android permission dialogs and waits until the user has answered them. */
    suspend fun requestAndroidPermissions(names: List<String>) {
        check(pendingRequest == null) { "A permission request is already open." }
        val done = CompletableDeferred<Unit>()
        pendingRequest = done
        requestPermissions(names.toTypedArray(), PERMISSION_REQUEST)
        try {
            done.await()
        } finally {
            pendingRequest = null
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == PERMISSION_REQUEST) pendingRequest?.complete(Unit)
    }

    /** Shows the system file picker. Returns null when the user cancels. */
    suspend fun createDocument(suggestedName: String, mimeType: String): Uri? {
        check(pendingDocument == null) { "The file picker is already open." }
        val done = CompletableDeferred<Uri?>()
        pendingDocument = done
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType(mimeType)
            .putExtra(Intent.EXTRA_TITLE, suggestedName)
        try {
            @Suppress("DEPRECATION")
            startActivityForResult(intent, CREATE_DOCUMENT)
            return done.await()
        } finally {
            pendingDocument = null
        }
    }

    @Deprecated("Still the way FlutterActivity receives results.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == CREATE_DOCUMENT) {
            pendingDocument?.complete(data?.data.takeIf { resultCode == RESULT_OK })
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        NativeApi.setUp(flutterEngine.dartExecutor.binaryMessenger, null)
        bridgeScope?.cancel()
        bridgeScope = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    private companion object {
        const val PERMISSION_REQUEST = 41
        const val CREATE_DOCUMENT = 42
    }
}
