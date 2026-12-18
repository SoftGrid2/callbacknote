package com.callbacknote.app.data

import android.content.Context
import android.database.sqlite.SQLiteDatabase
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import java.io.File
import kotlinx.coroutines.test.runTest
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith

/** A phone with the Phase 1 database must keep its data after the update. */
@RunWith(AndroidJUnit4::class)
class MigrationTest {
    private val context = ApplicationProvider.getApplicationContext<Context>()

    @Test
    fun version1UpgradesWithoutLosingRecords() = runTest {
        val file = context.getDatabasePath("migration-test.db").apply { parentFile?.mkdirs(); delete() }
        createVersion1(file)

        val database = Room.databaseBuilder(context, AppDatabase::class.java, file.path).build()
        val record = database.callRecords().get(1)!!
        assertEquals("+919812345678", record.number)
        assertEquals(SmsStatus.SENT, record.smsStatus)
        assertEquals(0, record.smsAttempt)
        assertEquals(null, record.subscriptionId)
        database.close()
    }

    /** Builds the database exactly as version 1 created it, from its exported schema. */
    private fun createVersion1(file: File) {
        val schema = JSONObject(File("schemas/${AppDatabase::class.java.name}/1.json").readText())
            .getJSONObject("database")
        val db = SQLiteDatabase.openOrCreateDatabase(file, null)
        val entities = schema.getJSONArray("entities")
        for (i in 0 until entities.length()) {
            val entity = entities.getJSONObject(i)
            val table = entity.getString("tableName")
            db.execSQL(entity.getString("createSql").replace("\${TABLE_NAME}", table))
            val indices = entity.optJSONArray("indices") ?: continue
            for (j in 0 until indices.length()) {
                db.execSQL(indices.getJSONObject(j).getString("createSql").replace("\${TABLE_NAME}", table))
            }
        }
        val setup = schema.getJSONArray("setupQueries")
        for (i in 0 until setup.length()) db.execSQL(setup.getString(i))
        db.execSQL(
            "INSERT INTO call_records (id, callLogId, number, name, callTimeMillis, smsStatus, " +
                "whatsAppStatus) VALUES (1, 10, '+919812345678', NULL, 0, 'SENT', 'NOTIFIED')",
        )
        db.version = 1
        db.close()
    }
}
