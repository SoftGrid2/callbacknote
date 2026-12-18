package com.callbacknote.app.bridge

import com.callbacknote.app.data.AppDatabase
import com.callbacknote.app.data.SettingsStore
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.flow.drop
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.merge
import kotlinx.coroutines.launch

/** Tells the open Flutter screens when the database or the settings change. */
class DataChangeStream(
    private val database: AppDatabase,
    private val settings: SettingsStore,
    private val scope: CoroutineScope,
) : DataChangesStreamHandler() {
    private var job: Job? = null

    override fun onListen(p0: Any?, sink: PigeonEventSink<DataChange>) {
        job?.cancel()
        job = scope.launch {
            merge(
                database.invalidationTracker
                    .createFlow("call_records", "daily_stats", emitInitialState = false)
                    .map { DataChange.RECORDS },
                database.invalidationTracker
                    .createFlow("list_numbers", emitInitialState = false)
                    .map { DataChange.NUMBERS },
                settings.settings.drop(1).map { DataChange.SETTINGS },
            ).collect(sink::success)
        }
    }

    override fun onCancel(p0: Any?) {
        job?.cancel()
        job = null
    }
}
