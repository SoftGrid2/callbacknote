package com.callbacknote.app.data

import androidx.room.ColumnInfo
import androidx.room.Entity
import androidx.room.Index
import androidx.room.PrimaryKey

/** One row in History. */
@Entity(
    tableName = "call_records",
    indices = [
        Index("callLogId", unique = true),
        Index("callTimeMillis"),
        Index("number", "callTimeMillis"),
    ],
)
data class CallRecordEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    /** Unique, so one call can never create two messages. */
    val callLogId: Long,
    /** E.164 when the number is valid, otherwise exactly as it was dialled. */
    val number: String,
    val name: String?,
    val callTimeMillis: Long,
    val smsStatus: SmsStatus,
    val whatsAppStatus: WhatsAppStatus,
    val skipReason: SkipReason? = null,
    val smsFailure: SmsFailure? = null,
    /** The SIM the SMS was sent from. */
    @ColumnInfo(defaultValue = "NULL") val subscriptionId: Int? = null,
    /** Raised by "Send again", so results of an older attempt are ignored. */
    @ColumnInfo(defaultValue = "0") val smsAttempt: Int = 0,
    @ColumnInfo(defaultValue = "0") val smsPartsTotal: Int = 0,
    @ColumnInfo(defaultValue = "0") val smsPartsDone: Int = 0,
    @ColumnInfo(defaultValue = "NULL") val smsStartedAtMillis: Long? = null,
)

/** Calls that were already handled. Kept when History is cleared. */
@Entity(tableName = "processed_calls")
data class ProcessedCallEntity(
    @PrimaryKey val callLogId: Long,
    val processedAtMillis: Long,
)

/**
 * A number that was already contacted on a day. The primary key enforces the once-per-day rule
 * in the database. Kept when History is cleared.
 */
@Entity(tableName = "daily_contacts", primaryKeys = ["number", "epochDay"])
data class DailyContactEntity(
    val number: String,
    val epochDay: Long,
)

/** Counters for one calendar day. Kept when History is cleared, so the SMS limit still holds. */
@Entity(tableName = "daily_stats")
data class DailyStatsEntity(
    @PrimaryKey val epochDay: Long,
    val unansweredCalls: Int = 0,
    val smsSent: Int = 0,
    /** Operators count parts, not messages, so the daily limit uses this. */
    val smsParts: Int = 0,
    val chatsOpened: Int = 0,
)

/** False for numbers that can never get an SMS or a WhatsApp message. */
val CallRecordEntity.canMessage: Boolean
    get() = number.startsWith("+") && skipReason !in NOT_MESSAGEABLE

private val NOT_MESSAGEABLE = setOf(
    SkipReason.INVALID_NUMBER,
    SkipReason.SERVICE_NUMBER,
    SkipReason.LANDLINE,
)

@Entity(tableName = "list_numbers", primaryKeys = ["number", "type"])
data class ListNumberEntity(
    /** E.164 */
    val number: String,
    val type: ListType,
    val label: String?,
    val addedAtMillis: Long,
)
