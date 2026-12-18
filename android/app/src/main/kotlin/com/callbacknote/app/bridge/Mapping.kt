package com.callbacknote.app.bridge

import com.callbacknote.app.data.AppSettings
import com.callbacknote.app.data.CallRecordEntity
import com.callbacknote.app.data.DailyStatsEntity
import com.callbacknote.app.data.ListNumberEntity
import com.callbacknote.app.data.ListType
import com.callbacknote.app.data.canMessage

/** The bridge enums and the stored enums use the same names. MappingTest checks this. */
internal inline fun <reified T : Enum<T>> Enum<*>.mapTo(): T = enumValueOf<T>(name)

private inline fun <reified T : Enum<T>> Enum<*>?.mapOr(default: T): T =
    if (this == null) default else enumValueOf<T>(name)

internal fun AppSettings.toBridge() = Settings(
    automationEnabled = automationEnabled,
    businessName = businessName,
    smsTemplate = smsTemplate,
    whatsAppTemplate = whatsAppTemplate,
    smsEnabled = smsEnabled,
    whatsAppEnabled = whatsAppEnabled,
    simChoice = simChoice.mapTo(),
    whatsAppApp = whatsAppApp.mapTo(),
    openWhatsAppAutomatically = openWhatsAppAutomatically,
    sendingMode = sendingMode.mapTo(),
    dailySmsLimit = dailySmsLimit.toLong(),
    defaultCountry = defaultCountry,
    themeMode = themeMode.mapTo(),
    onboardingCompleted = onboardingCompleted,
)

internal fun AppSettings.with(patch: SettingsPatch) = copy(
    businessName = patch.businessName?.trim() ?: businessName,
    smsTemplate = patch.smsTemplate?.trim() ?: smsTemplate,
    whatsAppTemplate = patch.whatsAppTemplate?.trim() ?: whatsAppTemplate,
    smsEnabled = patch.smsEnabled ?: smsEnabled,
    whatsAppEnabled = patch.whatsAppEnabled ?: whatsAppEnabled,
    simChoice = patch.simChoice.mapOr(simChoice),
    whatsAppApp = patch.whatsAppApp.mapOr(whatsAppApp),
    openWhatsAppAutomatically = patch.openWhatsAppAutomatically ?: openWhatsAppAutomatically,
    sendingMode = patch.sendingMode.mapOr(sendingMode),
    dailySmsLimit = patch.dailySmsLimit?.toInt() ?: dailySmsLimit,
    defaultCountry = patch.defaultCountry ?: defaultCountry,
    themeMode = patch.themeMode.mapOr(themeMode),
    onboardingCompleted = patch.onboardingCompleted ?: onboardingCompleted,
)

internal fun CallRecordEntity.toBridge(
    blocked: Set<String>,
    customers: Set<String>,
) = CallRecord(
    id = id,
    number = number,
    name = name,
    callTimeMillis = callTimeMillis,
    smsStatus = smsStatus.mapTo(),
    whatsAppStatus = whatsAppStatus.mapTo(),
    skipReason = skipReason?.mapTo<SkipReason>(),
    smsFailure = smsFailure?.mapTo<SmsFailure>(),
    canMessage = canMessage,
    isBlocked = number in blocked,
    isCustomer = number in customers,
)

internal fun NumberList.toStored() = when (this) {
    NumberList.BLOCKED -> ListType.BLOCKED
    NumberList.CUSTOMERS -> ListType.CUSTOMER
}

internal fun ListNumberEntity.toBridge() =
    ListedNumber(number = number, label = label, addedAtMillis = addedAtMillis)

internal fun DailyStatsEntity?.toBridge() = TodayStats(
    unansweredCalls = (this?.unansweredCalls ?: 0).toLong(),
    smsSent = (this?.smsSent ?: 0).toLong(),
    chatsOpened = (this?.chatsOpened ?: 0).toLong(),
)
