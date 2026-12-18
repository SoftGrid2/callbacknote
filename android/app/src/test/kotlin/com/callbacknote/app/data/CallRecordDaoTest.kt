package com.callbacknote.app.data

import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import kotlinx.coroutines.test.runTest
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith

@RunWith(AndroidJUnit4::class)
class CallRecordDaoTest {
    private lateinit var database: AppDatabase
    private val dao get() = database.callRecords()

    @Before
    fun open() {
        database = Room.inMemoryDatabaseBuilder(
            ApplicationProvider.getApplicationContext(),
            AppDatabase::class.java,
        ).build()
    }

    @After
    fun close() = database.close()

    private fun record(
        callLogId: Long,
        number: String = "+919800000001",
        name: String? = null,
        sms: SmsStatus = SmsStatus.SENT,
        skip: SkipReason? = null,
    ) = CallRecordEntity(
        callLogId = callLogId,
        number = number,
        name = name,
        callTimeMillis = callLogId * 1000,
        smsStatus = sms,
        whatsAppStatus = WhatsAppStatus.NOTIFIED,
        skipReason = skip,
    )

    private suspend fun find(
        sms: SmsStatus? = null,
        skipped: Boolean = false,
        search: String = "",
        limit: Int = 50,
    ) = dao.find(sms, skipped, escapeLike(search), limit).map { it.callLogId }

    @Test
    fun oneCallCanHaveOnlyOneRecord() = runTest {
        dao.insert(record(7))
        assertEquals(-1L, dao.insert(record(7, sms = SmsStatus.FAILED)))
        assertEquals(SmsStatus.SENT, dao.find(null, false, "", 10).single().smsStatus)
    }

    @Test
    fun newestFirstAndLimited() = runTest {
        listOf(1L, 3L, 2L).forEach { dao.insert(record(it)) }
        assertEquals(listOf(3L, 2L), find(limit = 2))
    }

    @Test
    fun filters() = runTest {
        dao.insert(record(1))
        dao.insert(record(2, sms = SmsStatus.FAILED))
        dao.insert(record(3, sms = SmsStatus.SKIPPED, skip = SkipReason.BLOCKED))
        dao.insert(record(4, sms = SmsStatus.OFF, skip = SkipReason.BLOCKED))
        assertEquals(listOf(1L), find(sms = SmsStatus.SENT))
        assertEquals(listOf(2L), find(sms = SmsStatus.FAILED))
        assertEquals(listOf(4L, 3L), find(skipped = true))
    }

    @Test
    fun searchMatchesNameOrNumberAndTreatsWildcardsAsText() = runTest {
        dao.insert(record(1, number = "+919811112222", name = "Asha"))
        dao.insert(record(2, number = "+919833334444", name = "50% Traders"))
        assertEquals(listOf(1L), find(search = "ash"))
        assertEquals(listOf(2L), find(search = "3333"))
        assertEquals(listOf(2L), find(search = "%"))
        assertEquals(emptyList<Long>(), find(search = "_"))
    }

    @Test
    fun statsAreKeptPerDay() = runTest {
        database.dailyStats().put(DailyStatsEntity(epochDay = 10, smsSent = 4))
        assertEquals(4, database.dailyStats().get(10)?.smsSent)
        assertNull(database.dailyStats().get(11))
    }
}
