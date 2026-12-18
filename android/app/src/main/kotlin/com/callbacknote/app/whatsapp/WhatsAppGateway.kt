package com.callbacknote.app.whatsapp

import com.callbacknote.app.data.WhatsAppApp

data class WhatsAppChat(
    val recordId: Long,
    /** The saved name, or the number. */
    val title: String,
    /** E.164 */
    val number: String,
    val text: String,
    val app: WhatsAppApp,
)

interface WhatsAppGateway {
    fun isInstalled(app: WhatsAppApp): Boolean

    /**
     * Shows the "did not answer" notification. With [openNow], also opens the chat when Android
     * allows it at this moment.
     */
    fun showUnanswered(chat: WhatsAppChat, openNow: Boolean)
}
