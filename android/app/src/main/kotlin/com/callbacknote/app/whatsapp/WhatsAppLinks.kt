package com.callbacknote.app.whatsapp

import android.content.Intent
import android.net.Uri
import com.callbacknote.app.data.WhatsAppApp

object WhatsAppLinks {
    fun packageName(app: WhatsAppApp) = when (app) {
        WhatsAppApp.WHATSAPP -> "com.whatsapp"
        WhatsAppApp.WHATSAPP_BUSINESS -> "com.whatsapp.w4b"
    }

    /** https://wa.me/<number without +>?text=<encoded text>. Spaces become %20, not +. */
    fun chatUri(e164: String, text: String): Uri =
        Uri.parse("https://wa.me/${e164.filter(Char::isDigit)}?text=${Uri.encode(text)}")

    fun chatIntent(e164: String, text: String, app: WhatsAppApp): Intent =
        Intent(Intent.ACTION_VIEW, chatUri(e164, text)).setPackage(packageName(app))
}
