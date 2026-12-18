package com.callbacknote.app.call

import com.callbacknote.app.data.SmsFailure
import com.callbacknote.app.data.WhatsAppApp
import com.callbacknote.app.rules.SmsLength
import com.callbacknote.app.sms.SmsGateway
import com.callbacknote.app.sms.SmsPreparation
import com.callbacknote.app.sms.SmsRequest
import com.callbacknote.app.whatsapp.WhatsAppChat
import com.callbacknote.app.whatsapp.WhatsAppGateway
import java.time.Clock
import java.time.Instant
import java.time.ZoneId

class FakeCallLog : CallLogSource {
    val entries = mutableListOf<CallLogEntry>()

    /** Entries that show up only after this many reads, like a slow phone. */
    var hiddenReads = 0
    var reads = 0

    override suspend fun newestId(): Long? = entries.maxOfOrNull { it.id }

    override suspend fun entriesAfter(id: Long): List<CallLogEntry> {
        reads++
        if (reads <= hiddenReads) return emptyList()
        return entries.filter { it.id > id }.sortedBy { it.id }
    }
}

class FakeSms : SmsGateway {
    val dispatched = mutableListOf<SmsRequest>()
    var prepareFailure: SmsFailure? = null

    override fun prepare(request: SmsRequest): SmsPreparation {
        prepareFailure?.let { return SmsPreparation.Failed(it) }
        val parts = SmsLength.count(request.text).parts
        return SmsPreparation.Ready(List(parts) { "part $it" }, subscriptionId = 7)
    }

    override fun dispatch(request: SmsRequest, ready: SmsPreparation.Ready): SmsFailure? {
        dispatched += request
        return null
    }
}

class FakeWhatsApp : WhatsAppGateway {
    var installed = true
    val shown = mutableListOf<Pair<WhatsAppChat, Boolean>>()

    override fun isInstalled(app: WhatsAppApp) = installed

    override fun showUnanswered(chat: WhatsAppChat, openNow: Boolean) {
        shown += chat to openNow
    }
}

class TestClock(var now: Instant, private val zone: ZoneId) : Clock() {
    override fun getZone(): ZoneId = zone
    override fun withZone(zone: ZoneId) = TestClock(now, zone)
    override fun instant(): Instant = now
}
