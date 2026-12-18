package com.callbacknote.app.data

import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.MutablePreferences
import androidx.datastore.preferences.core.Preferences
import androidx.datastore.preferences.core.booleanPreferencesKey
import androidx.datastore.preferences.core.edit
import androidx.datastore.preferences.core.intPreferencesKey
import androidx.datastore.preferences.core.longPreferencesKey
import androidx.datastore.preferences.core.stringPreferencesKey
import androidx.datastore.preferences.core.stringSetPreferencesKey
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.distinctUntilChanged
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.map

data class AppSettings(
    val automationEnabled: Boolean = false,
    val businessName: String = "",
    val smsTemplate: String,
    val whatsAppTemplate: String,
    val smsEnabled: Boolean = true,
    val whatsAppEnabled: Boolean = true,
    val simChoice: SimChoice = SimChoice.SAME_AS_CALL,
    val whatsAppApp: WhatsAppApp = WhatsAppApp.WHATSAPP,
    val openWhatsAppAutomatically: Boolean = false,
    val sendingMode: SendingMode = SendingMode.EVERYONE_EXCEPT_BLOCKED,
    val dailySmsLimit: Int = 90,
    val defaultCountry: String = "IN",
    val themeMode: AppThemeMode = AppThemeMode.SYSTEM,
    val onboardingCompleted: Boolean = false,
)

class SettingsStore(
    private val store: DataStore<Preferences>,
    private val defaultMessage: String,
) {
    val settings: Flow<AppSettings> = store.data.map(::read).distinctUntilChanged()

    suspend fun get(): AppSettings = settings.first()

    /**
     * Changes the settings in one atomic step and returns the saved result. The automation switch is
     * changed only through [setAutomation].
     */
    suspend fun update(change: (AppSettings) -> AppSettings): AppSettings =
        read(
            store.edit { prefs ->
                val next = change(read(prefs))
                require(next.dailySmsLimit in DAILY_LIMIT_RANGE) {
                    "The daily SMS limit must be between ${DAILY_LIMIT_RANGE.first} and ${DAILY_LIMIT_RANGE.last}."
                }
                require(next.defaultCountry.matches(Regex("[A-Z]{2}"))) {
                    "The country must be a two-letter code."
                }
                if (next.automationEnabled) {
                    // Messages must never go out without a name or with an empty text.
                    require(next.businessName.isNotBlank()) { "The business name is needed." }
                    require(next.smsEnabled || next.whatsAppEnabled) { "SMS or WhatsApp is needed." }
                    require(!next.smsEnabled || next.smsTemplate.isNotBlank()) { "SMS text is needed." }
                    require(!next.whatsAppEnabled || next.whatsAppTemplate.isNotBlank()) {
                        "WhatsApp text is needed."
                    }
                }
                write(prefs, next)
            },
        )

    /** The newest call log entry that was already looked at, or null before the first start. */
    suspend fun lastProcessedCallLogId(): Long? = store.data.first()[LAST_CALL_LOG_ID]

    suspend fun setLastProcessedCallLogId(id: Long) {
        store.edit { it[LAST_CALL_LOG_ID] = id }
    }

    /** Turns the automation on or off. Turning it on starts after [newestCallLogId]. */
    suspend fun setAutomation(enabled: Boolean, newestCallLogId: Long?) {
        store.edit { prefs ->
            prefs[AUTOMATION] = enabled
            if (enabled) prefs[LAST_CALL_LOG_ID] = newestCallLogId ?: 0L
        }
    }

    /** Android permissions the app has asked for at least once. */
    suspend fun askedPermissions(): Set<String> = store.data.first()[ASKED_PERMISSIONS].orEmpty()

    suspend fun markAsked(permissions: Collection<String>) {
        store.edit { it[ASKED_PERMISSIONS] = it[ASKED_PERMISSIONS].orEmpty() + permissions }
    }

    private fun read(prefs: Preferences): AppSettings {
        val defaults = AppSettings(smsTemplate = defaultMessage, whatsAppTemplate = defaultMessage)
        return AppSettings(
            automationEnabled = prefs[AUTOMATION] ?: defaults.automationEnabled,
            businessName = prefs[BUSINESS_NAME] ?: defaults.businessName,
            smsTemplate = prefs[SMS_TEMPLATE] ?: defaults.smsTemplate,
            whatsAppTemplate = prefs[WHATSAPP_TEMPLATE] ?: defaults.whatsAppTemplate,
            smsEnabled = prefs[SMS_ENABLED] ?: defaults.smsEnabled,
            whatsAppEnabled = prefs[WHATSAPP_ENABLED] ?: defaults.whatsAppEnabled,
            simChoice = prefs[SIM_CHOICE].toEnum(defaults.simChoice),
            whatsAppApp = prefs[WHATSAPP_APP].toEnum(defaults.whatsAppApp),
            openWhatsAppAutomatically = prefs[OPEN_WHATSAPP] ?: defaults.openWhatsAppAutomatically,
            sendingMode = prefs[SENDING_MODE].toEnum(defaults.sendingMode),
            dailySmsLimit = prefs[DAILY_LIMIT] ?: defaults.dailySmsLimit,
            defaultCountry = prefs[COUNTRY] ?: defaults.defaultCountry,
            themeMode = prefs[THEME].toEnum(defaults.themeMode),
            onboardingCompleted = prefs[ONBOARDING_DONE] ?: defaults.onboardingCompleted,
        )
    }

    private fun write(
        prefs: MutablePreferences,
        value: AppSettings,
    ) {
        prefs[BUSINESS_NAME] = value.businessName
        prefs[SMS_TEMPLATE] = value.smsTemplate
        prefs[WHATSAPP_TEMPLATE] = value.whatsAppTemplate
        prefs[SMS_ENABLED] = value.smsEnabled
        prefs[WHATSAPP_ENABLED] = value.whatsAppEnabled
        prefs[SIM_CHOICE] = value.simChoice.name
        prefs[WHATSAPP_APP] = value.whatsAppApp.name
        prefs[OPEN_WHATSAPP] = value.openWhatsAppAutomatically
        prefs[SENDING_MODE] = value.sendingMode.name
        prefs[DAILY_LIMIT] = value.dailySmsLimit
        prefs[COUNTRY] = value.defaultCountry
        prefs[THEME] = value.themeMode.name
        prefs[ONBOARDING_DONE] = value.onboardingCompleted
    }

    companion object {
        val DAILY_LIMIT_RANGE = 1..1000

        private val AUTOMATION = booleanPreferencesKey("automation_enabled")
        private val BUSINESS_NAME = stringPreferencesKey("business_name")
        private val SMS_TEMPLATE = stringPreferencesKey("sms_template")
        private val WHATSAPP_TEMPLATE = stringPreferencesKey("whatsapp_template")
        private val SMS_ENABLED = booleanPreferencesKey("sms_enabled")
        private val WHATSAPP_ENABLED = booleanPreferencesKey("whatsapp_enabled")
        private val SIM_CHOICE = stringPreferencesKey("sim_choice")
        private val WHATSAPP_APP = stringPreferencesKey("whatsapp_app")
        private val OPEN_WHATSAPP = booleanPreferencesKey("open_whatsapp_automatically")
        private val SENDING_MODE = stringPreferencesKey("sending_mode")
        private val DAILY_LIMIT = intPreferencesKey("daily_sms_limit")
        private val COUNTRY = stringPreferencesKey("default_country")
        private val THEME = stringPreferencesKey("theme_mode")
        private val LAST_CALL_LOG_ID = longPreferencesKey("last_processed_call_log_id")
        private val ONBOARDING_DONE = booleanPreferencesKey("onboarding_completed")
        private val ASKED_PERMISSIONS = stringSetPreferencesKey("asked_permissions")
    }
}

private inline fun <reified T : Enum<T>> String?.toEnum(default: T): T =
    enumValues<T>().firstOrNull { it.name == this } ?: default
