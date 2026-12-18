package com.callbacknote.app.numbers

import com.callbacknote.app.data.ListNumberDao
import com.callbacknote.app.data.ListNumberEntity
import com.callbacknote.app.data.ListType
import com.callbacknote.app.data.escapeLike
import com.callbacknote.app.rules.NumberClassifier
import java.time.Clock

sealed interface AddOutcome {
    data class Added(val e164: String) : AddOutcome
    data class Duplicate(val e164: String) : AddOutcome
    data object Invalid : AddOutcome
}

/** The Blocked and Customers lists. Numbers are kept in E.164, so each number is listed once. */
class NumberLists(
    private val dao: ListNumberDao,
    private val classifier: NumberClassifier,
    private val clock: Clock = Clock.systemDefaultZone(),
) {
    suspend fun add(type: ListType, number: String, label: String?, defaultCountry: String): AddOutcome {
        val e164 = classifier.toE164(number, defaultCountry) ?: return AddOutcome.Invalid
        val entry = ListNumberEntity(
            number = e164,
            type = type,
            label = label?.trim()?.takeIf { it.isNotEmpty() },
            addedAtMillis = clock.millis(),
        )
        return if (dao.insert(entry) == -1L) AddOutcome.Duplicate(e164) else AddOutcome.Added(e164)
    }

    /** Puts back a removed entry with its old date, so it returns to the same place. */
    suspend fun restore(entry: ListNumberEntity) {
        dao.insert(entry)
    }

    suspend fun remove(type: ListType, e164: String) = dao.delete(e164, type) > 0

    /** Matches part of the label, or the digits of the number however they are typed. */
    suspend fun find(type: ListType, search: String): List<ListNumberEntity> {
        val text = search.trim()
        val digits = text.filter(Char::isDigit)
        return dao.find(type, escapeLike(text), digits)
    }
}
