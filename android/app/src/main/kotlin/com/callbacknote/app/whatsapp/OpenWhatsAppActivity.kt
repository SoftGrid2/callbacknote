package com.callbacknote.app.whatsapp

import android.app.Activity
import android.app.NotificationManager
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.widget.Toast
import com.callbacknote.app.CallBackNoteApp
import com.callbacknote.app.R
import com.callbacknote.app.data.WhatsAppApp
import kotlinx.coroutines.launch

/**
 * A screen without a window, started from the notification. Android 12 and newer do not let a
 * service or receiver open another app after a notification tap, so an activity is used.
 */
class OpenWhatsAppActivity : Activity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val chat = chatFrom(intent)
        if (chat != null) open(chat)
        finish()
    }

    private fun open(chat: WhatsAppChat) {
        getSystemService(NotificationManager::class.java)
            .cancel(Notifications.UNANSWERED_TAG, chat.recordId.toInt())
        val app = application as CallBackNoteApp
        try {
            startActivity(WhatsAppLinks.chatIntent(chat.number, chat.text, chat.app))
            app.scope.launch { app.callProcessor.onChatOpened(chat.recordId) }
        } catch (e: ActivityNotFoundException) {
            val name = getString(
                if (chat.app == WhatsAppApp.WHATSAPP) R.string.whatsapp else R.string.whatsapp_business,
            )
            Toast.makeText(this, getString(R.string.whatsapp_not_installed, name), Toast.LENGTH_LONG)
                .show()
            app.scope.launch { app.callProcessor.onWhatsAppMissing(chat.recordId) }
        }
    }

    companion object {
        private const val EXTRA_TITLE = "title"
        private const val EXTRA_NUMBER = "number"
        private const val EXTRA_TEXT = "text"
        private const val EXTRA_APP = "app"

        fun intent(context: Context, chat: WhatsAppChat): Intent =
            Intent(context, OpenWhatsAppActivity::class.java)
                // A different URI for each record, so notifications do not replace each other.
                .setData(Uri.parse("callbacknote://chat/${chat.recordId}"))
                .putExtra(EXTRA_TITLE, chat.title)
                .putExtra(EXTRA_NUMBER, chat.number)
                .putExtra(EXTRA_TEXT, chat.text)
                .putExtra(EXTRA_APP, chat.app.name)

        private fun chatFrom(intent: Intent): WhatsAppChat? {
            val recordId = intent.data?.lastPathSegment?.toLongOrNull() ?: return null
            return WhatsAppChat(
                recordId = recordId,
                title = intent.getStringExtra(EXTRA_TITLE).orEmpty(),
                number = intent.getStringExtra(EXTRA_NUMBER) ?: return null,
                text = intent.getStringExtra(EXTRA_TEXT).orEmpty(),
                app = WhatsAppApp.entries.firstOrNull { it.name == intent.getStringExtra(EXTRA_APP) }
                    ?: WhatsAppApp.WHATSAPP,
            )
        }
    }
}
