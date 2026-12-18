package com.callbacknote.app.data

import android.content.Context
import androidx.room.AutoMigration
import androidx.room.Dao
import androidx.room.Database
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import androidx.room.Room
import androidx.room.RoomDatabase
import androidx.room.Transaction

@Dao
interface CallRecordDao {
    /** Returns -1 when the call already has a record. */
    @Insert(onConflict = OnConflictStrategy.IGNORE)
    suspend fun insert(record: CallRecordEntity): Long

    @Query("SELECT * FROM call_records WHERE id = :id")
    suspend fun get(id: Long): CallRecordEntity?

    /** Only the records. Counters and the once-a-day rule are in other tables and stay. */
    @Query("DELETE FROM call_records")
    suspend fun deleteAll()

    /**
     * Newest first. A null [smsStatus] matches every record. [onlySkipped] also finds records where
     * SMS is off and only WhatsApp was skipped. [search] must already be escaped with [escapeLike].
     */
    @Query(
        """
        SELECT * FROM call_records
        WHERE (:smsStatus IS NULL OR smsStatus = :smsStatus)
          AND (:onlySkipped = 0 OR skipReason IS NOT NULL)
          AND (:search = ''
               OR number LIKE '%' || :search || '%' ESCAPE '\'
               OR name LIKE '%' || :search || '%' ESCAPE '\')
        ORDER BY callTimeMillis DESC, id DESC
        LIMIT :limit
        """,
    )
    suspend fun find(
        smsStatus: SmsStatus?,
        onlySkipped: Boolean,
        search: String,
        limit: Int,
    ): List<CallRecordEntity>

    /** Used so that repeated calls on one day do not add the same record again. */
    @Query(
        """
        SELECT EXISTS(
            SELECT 1 FROM call_records
            WHERE number = :number AND callTimeMillis >= :fromMillis AND callTimeMillis < :toMillis
              AND (skipReason = :skipReason OR (:skipReason IS NULL AND skipReason IS NULL))
        )
        """,
    )
    suspend fun existsBetween(
        number: String,
        skipReason: SkipReason?,
        fromMillis: Long,
        toMillis: Long,
    ): Boolean

    @Query(
        """
        UPDATE call_records
        SET smsStatus = 'SENDING', smsFailure = NULL, smsAttempt = :attempt,
            smsPartsTotal = :parts, smsPartsDone = 0, smsStartedAtMillis = :startedAtMillis,
            subscriptionId = :subscriptionId
        WHERE id = :id
        """,
    )
    suspend fun markSmsSending(
        id: Long,
        attempt: Int,
        parts: Int,
        subscriptionId: Int?,
        startedAtMillis: Long,
    )

    @Query(
        """
        UPDATE call_records SET smsPartsDone = smsPartsDone + 1
        WHERE id = :id AND smsAttempt = :attempt AND smsStatus = 'SENDING'
        """,
    )
    suspend fun addSentPart(id: Long, attempt: Int): Int

    /** Returns 1 only for the call that completed the SMS. */
    @Query(
        """
        UPDATE call_records SET smsStatus = 'SENT'
        WHERE id = :id AND smsAttempt = :attempt AND smsStatus = 'SENDING'
          AND smsPartsDone >= smsPartsTotal
        """,
    )
    suspend fun completeSms(id: Long, attempt: Int): Int

    /** The first failed part decides the reason. */
    @Query(
        """
        UPDATE call_records SET smsStatus = 'FAILED', smsFailure = :failure
        WHERE id = :id AND smsAttempt = :attempt AND smsStatus = 'SENDING'
        """,
    )
    suspend fun failSms(id: Long, attempt: Int, failure: SmsFailure): Int

    /** An SMS whose result never arrived, for example because the phone was switched off. */
    @Query(
        """
        UPDATE call_records SET smsStatus = 'FAILED', smsFailure = 'UNKNOWN'
        WHERE smsStatus = 'SENDING' AND smsStartedAtMillis < :beforeMillis
        """,
    )
    suspend fun failStaleSms(beforeMillis: Long): Int

    @Query("UPDATE call_records SET whatsAppStatus = :status WHERE id = :id")
    suspend fun setWhatsAppStatus(id: Long, status: WhatsAppStatus)

    /** Returns 1 only the first time, so a chat is counted once. */
    @Query(
        """
        UPDATE call_records SET whatsAppStatus = 'CHAT_OPENED'
        WHERE id = :id AND whatsAppStatus != 'CHAT_OPENED'
        """,
    )
    suspend fun markChatOpened(id: Long): Int

    /** After the phone's call log was reset, its IDs start again from 1. */
    @Query("UPDATE call_records SET callLogId = -callLogId WHERE callLogId > :newestId")
    suspend fun detachCallLogIdsAbove(newestId: Long)
}

@Dao
interface ProcessedCallDao {
    /** Returns -1 when the call was already processed. */
    @Insert(onConflict = OnConflictStrategy.IGNORE)
    suspend fun insert(call: ProcessedCallEntity): Long

    @Query("DELETE FROM processed_calls WHERE callLogId > :newestId")
    suspend fun deleteAbove(newestId: Long)
}

@Dao
interface DailyContactDao {
    /** Returns -1 when the number was already contacted that day. */
    @Insert(onConflict = OnConflictStrategy.IGNORE)
    suspend fun insert(contact: DailyContactEntity): Long

    @Query(
        "SELECT EXISTS(SELECT 1 FROM daily_contacts WHERE number = :number AND epochDay = :epochDay)",
    )
    suspend fun exists(number: String, epochDay: Long): Boolean
}

@Dao
interface ListNumberDao {
    @Insert(onConflict = OnConflictStrategy.IGNORE)
    suspend fun insert(entry: ListNumberEntity): Long

    @Query(
        "SELECT EXISTS(SELECT 1 FROM list_numbers WHERE number = :number AND type = :type)",
    )
    suspend fun contains(number: String, type: ListType): Boolean

    /**
     * Newest first. [text] matches the label and [digits] the number; both must already be escaped
     * with [escapeLike]. Empty values match nothing, unless both are empty.
     */
    @Query(
        """
        SELECT * FROM list_numbers
        WHERE type = :type
          AND ((:text = '' AND :digits = '')
               OR (:text != '' AND label LIKE '%' || :text || '%' ESCAPE '\')
               OR (:digits != '' AND number LIKE '%' || :digits || '%' ESCAPE '\'))
        ORDER BY addedAtMillis DESC, number
        """,
    )
    suspend fun find(type: ListType, text: String, digits: String): List<ListNumberEntity>

    @Query("SELECT number FROM list_numbers WHERE type = :type")
    suspend fun numbers(type: ListType): List<String>

    @Query("DELETE FROM list_numbers WHERE number = :number AND type = :type")
    suspend fun delete(number: String, type: ListType): Int
}

@Dao
abstract class DailyStatsDao {
    @Query("SELECT * FROM daily_stats WHERE epochDay = :epochDay")
    abstract suspend fun get(epochDay: Long): DailyStatsEntity?

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    abstract suspend fun put(stats: DailyStatsEntity)

    @Query(
        """
        INSERT OR IGNORE INTO daily_stats (epochDay, unansweredCalls, smsSent, smsParts, chatsOpened)
        VALUES (:epochDay, 0, 0, 0, 0)
        """,
    )
    protected abstract suspend fun ensure(epochDay: Long)

    @Query(
        """
        UPDATE daily_stats SET
            unansweredCalls = unansweredCalls + :unanswered,
            smsSent = smsSent + :smsSent,
            smsParts = smsParts + :smsParts,
            chatsOpened = chatsOpened + :chatsOpened
        WHERE epochDay = :epochDay
        """,
    )
    protected abstract suspend fun increment(
        epochDay: Long,
        unanswered: Int,
        smsSent: Int,
        smsParts: Int,
        chatsOpened: Int,
    )

    @Transaction
    open suspend fun add(
        epochDay: Long,
        unanswered: Int = 0,
        smsSent: Int = 0,
        smsParts: Int = 0,
        chatsOpened: Int = 0,
    ) {
        ensure(epochDay)
        increment(epochDay, unanswered, smsSent, smsParts, chatsOpened)
    }
}

@Database(
    entities = [
        CallRecordEntity::class,
        ProcessedCallEntity::class,
        DailyContactEntity::class,
        DailyStatsEntity::class,
        ListNumberEntity::class,
    ],
    version = 2,
    autoMigrations = [AutoMigration(from = 1, to = 2)],
)
abstract class AppDatabase : RoomDatabase() {
    abstract fun callRecords(): CallRecordDao
    abstract fun processedCalls(): ProcessedCallDao
    abstract fun dailyContacts(): DailyContactDao
    abstract fun dailyStats(): DailyStatsDao
    abstract fun listNumbers(): ListNumberDao

    companion object {
        const val NAME = "callback_note.db"

        fun open(context: Context): AppDatabase =
            Room.databaseBuilder(context, AppDatabase::class.java, NAME).build()
    }
}

/** Makes %, _ and \ match themselves in a LIKE query. */
fun escapeLike(text: String): String = text.replace(Regex("""[\\%_]""")) { "\\" + it.value }
