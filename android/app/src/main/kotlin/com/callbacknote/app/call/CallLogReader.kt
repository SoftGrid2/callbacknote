package com.callbacknote.app.call

import android.content.Context
import android.database.Cursor
import android.provider.CallLog.Calls
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

class CallLogReader(private val context: Context) : CallLogSource {
    private val resolver get() = context.contentResolver

    /**
     * The classic sort argument, because some phones ignore the newer query arguments and would
     * return the oldest call instead.
     */
    override suspend fun newestId(): Long? = withContext(Dispatchers.IO) {
        resolver.query(Calls.CONTENT_URI, arrayOf(Calls._ID), null, null, "${Calls._ID} DESC")
            ?.use { cursor -> if (cursor.moveToFirst()) cursor.getLong(0) else null }
    }

    override suspend fun entriesAfter(id: Long): List<CallLogEntry> = withContext(Dispatchers.IO) {
        resolver.query(
            Calls.CONTENT_URI,
            PROJECTION,
            "${Calls._ID} > ?",
            arrayOf(id.toString()),
            "${Calls._ID} ASC",
        )?.use { cursor -> buildList { while (cursor.moveToNext()) add(cursor.toEntry()) } }
            .orEmpty()
    }

    private fun Cursor.toEntry() = CallLogEntry(
        id = getLong(0),
        number = getString(1),
        outgoing = getInt(2) == Calls.OUTGOING_TYPE,
        durationSeconds = getLong(3),
        dateMillis = getLong(4),
        cachedName = getString(5),
        account = PhoneAccountRef(getString(6), getString(7)),
    )

    private companion object {
        val PROJECTION = arrayOf(
            Calls._ID,
            Calls.NUMBER,
            Calls.TYPE,
            Calls.DURATION,
            Calls.DATE,
            Calls.CACHED_NAME,
            Calls.PHONE_ACCOUNT_COMPONENT_NAME,
            Calls.PHONE_ACCOUNT_ID,
        )
    }
}
