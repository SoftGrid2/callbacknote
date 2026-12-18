package com.callbacknote.app.numbers

import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.callbacknote.app.call.TestClock
import com.callbacknote.app.data.AppDatabase
import com.callbacknote.app.data.ListType
import com.callbacknote.app.rules.NumberClassifier
import java.time.Duration
import java.time.Instant
import java.time.ZoneId
import kotlinx.coroutines.test.runTest
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith

@RunWith(AndroidJUnit4::class)
class NumberListsTest {
    private val clock = TestClock(Instant.parse("2026-03-10T06:30:00Z"), ZoneId.of("Asia/Kolkata"))
    private lateinit var database: AppDatabase
    private lateinit var lists: NumberLists

    @Before
    fun open() {
        database = Room.inMemoryDatabaseBuilder(
            ApplicationProvider.getApplicationContext(),
            AppDatabase::class.java,
        ).build()
        lists = NumberLists(database.listNumbers(), NumberClassifier(), clock)
    }

    @After
    fun close() = database.close()

    @Test
    fun savesNumbersInE164AndRefusesDuplicates() = runTest {
        assertEquals(
            AddOutcome.Added("+919812345678"),
            lists.add(ListType.BLOCKED, "098123 45678", " Asha ", "IN"),
        )
        assertEquals(
            AddOutcome.Duplicate("+919812345678"),
            lists.add(ListType.BLOCKED, "+91 98123-45678", null, "IN"),
        )
        // The other list is separate.
        assertEquals(
            AddOutcome.Added("+919812345678"),
            lists.add(ListType.CUSTOMER, "9812345678", null, "IN"),
        )
        val saved = lists.find(ListType.BLOCKED, "").single()
        assertEquals("Asha", saved.label)
    }

    @Test
    fun refusesInvalidNumbers() = runTest {
        assertEquals(AddOutcome.Invalid, lists.add(ListType.BLOCKED, "12", null, "IN"))
        assertEquals(AddOutcome.Invalid, lists.add(ListType.BLOCKED, "hello", null, "IN"))
        assertTrue(lists.find(ListType.BLOCKED, "").isEmpty())
    }

    @Test
    fun searchesLabelAndDigits() = runTest {
        lists.add(ListType.CUSTOMER, "9812345678", "Asha Kulkarni", "IN")
        clock.now = clock.now.plus(Duration.ofMinutes(1))
        lists.add(ListType.CUSTOMER, "9922001100", "Ravi", "IN")

        assertEquals(listOf("Ravi", "Asha Kulkarni"), lists.find(ListType.CUSTOMER, "").map { it.label })
        assertEquals(listOf("Asha Kulkarni"), lists.find(ListType.CUSTOMER, "asha").map { it.label })
        assertEquals(listOf("Asha Kulkarni"), lists.find(ListType.CUSTOMER, "98123 45").map { it.label })
        assertEquals(listOf("Ravi"), lists.find(ListType.CUSTOMER, "22-00").map { it.label })
        assertTrue(lists.find(ListType.CUSTOMER, "50%").isEmpty())
    }

    @Test
    fun undoPutsTheNumberBackInItsPlace() = runTest {
        lists.add(ListType.BLOCKED, "9812345678", "Asha", "IN")
        clock.now = clock.now.plus(Duration.ofMinutes(1))
        lists.add(ListType.BLOCKED, "9922001100", null, "IN")
        val removed = lists.find(ListType.BLOCKED, "asha").single()

        assertTrue(lists.remove(ListType.BLOCKED, removed.number))
        assertEquals(1, lists.find(ListType.BLOCKED, "").size)
        lists.restore(removed)
        assertEquals(
            listOf("+919922001100", "+919812345678"),
            lists.find(ListType.BLOCKED, "").map { it.number },
        )
    }
}
