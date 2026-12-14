package com.example.billing.model

/** Запрос на списание. Сумма — в минорных единицах валюты (копейки/центы). */
data class PaymentRequest(
    val requestId: String,
    val amount: Int,
)

enum class PaymentResult {
    /** Платеж принят, баланс уменьшен. */
    PROCESSED,

    /** BILLING-PAY-002: дубликат — возврат результата первой обработки,
     *  состояние не изменилось. */
    DUPLICATE,

    /** BILLING-PAY-001: сумма превышает баланс — отказ, состояние не изменилось. */
    REJECTED_INSUFFICIENT_FUNDS,

    /** BILLING-PAY-003: amount <= 0. */
    REJECTED_NON_POSITIVE_AMOUNT,
}

data class PaymentResponse(
    val requestId: String,
    val result: PaymentResult,
    val balance: Int,
    val message: String? = null,
)