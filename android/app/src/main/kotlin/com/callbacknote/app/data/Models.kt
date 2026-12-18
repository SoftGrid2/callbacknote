package com.callbacknote.app.data

// Stored by name in Room and DataStore. Do not rename a value without a migration.

enum class SimChoice { SAME_AS_CALL, SIM1, SIM2 }

enum class WhatsAppApp { WHATSAPP, WHATSAPP_BUSINESS }

enum class SendingMode { EVERYONE_EXCEPT_BLOCKED, ONLY_CUSTOMERS }

enum class AppThemeMode { SYSTEM, LIGHT, DARK }

enum class SmsStatus { OFF, SKIPPED, SENDING, SENT, FAILED }

enum class WhatsAppStatus { OFF, SKIPPED, NOT_INSTALLED, NOTIFIED, CHAT_OPENED }

enum class SkipReason {
    INVALID_NUMBER,
    SERVICE_NUMBER,
    LANDLINE,
    BLOCKED,
    NOT_CUSTOMER,
    ALREADY_MESSAGED_TODAY,
    DAILY_LIMIT_REACHED,
}

enum class SmsFailure {
    NO_SIGNAL,
    NO_BALANCE_OR_REJECTED,
    PERMISSION_MISSING,
    AIRPLANE_MODE,
    NO_SIM,
    /** Android refused, usually after many SMS in a short time. */
    BLOCKED_BY_ANDROID,
    UNKNOWN,
}

enum class ListType { BLOCKED, CUSTOMER }
