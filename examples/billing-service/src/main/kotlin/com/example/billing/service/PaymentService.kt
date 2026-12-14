package com.example.billing.service

import com.example.billing.model.PaymentRequest
import com.example.billing.model.PaymentResponse
import com.example.billing.model.PaymentResult
import java.util.concurrent.ConcurrentHashMap
import org.springframework.stereotype.Service

/**
 * Платежный сервис. Формальная модель — verification/Billing.lean:
 *
 *  - INV-PAY-001 (BILLING-PAY-001): платеж amount > balance отклоняется,
 *    баланс никогда не становится отрицательным;
 *  - INV-PAY-002 (BILLING-PAY-002): повторный requestId не меняет состояние.
 *
 * Изменения в этом файле, затрагивающие эти свойства, требуют гейтов
 * openspec-lean-kit (см. openspec/project.md и AGENTS.md).
 */
@Service
class PaymentService {

    private val balances = ConcurrentHashMap<String, Int>()

    /** Ключи — ровно те `requestId`, которые успешно обработаны: аналог
     *  поля `processed` в Lean-модели (успех — единственное изменение
     *  состояния, добавляющее id в `processed`). */
    private val processedResults = ConcurrentHashMap<String, PaymentResponse>()

    fun openAccount(accountId: String, initialBalance: Int): Int {
        require(initialBalance >= 0) { "начальный баланс не может быть отрицательным" }
        balances[accountId] = initialBalance
        return initialBalance
    }

    /**
     * Зеркало `Billing.processPayment`: тот же порядок веток
     * (идемпотентность → контроль суммы → списание) и то же правило
     * запоминания — успешный платеж добавляет `requestId` в реестр
     * обработанных (как `processed := r.requestId :: s.processed` в модели),
     * отказ запроса не запоминает: повтор с тем же `requestId` пересчитывается.
     */
    fun process(accountId: String, request: PaymentRequest): PaymentResponse {
        synchronized(this) {
            processedResults[request.requestId]?.let { first ->
                // BILLING-PAY-002: дубликат — состояние не трогаем.
                return first.copy(message = "duplicate")
            }

            val balance = balances[accountId]
                ?: return PaymentResponse(request.requestId, PaymentResult.REJECTED_INSUFFICIENT_FUNDS, 0, "нет счета")

            if (request.amount <= 0) {
                // BILLING-PAY-003: не критично, инвариант не нарушается.
                return PaymentResponse(request.requestId, PaymentResult.REJECTED_NON_POSITIVE_AMOUNT, balance,
                    "amount must be positive")
            }

            if (request.amount > balance) {
                // BILLING-PAY-001 (INV-PAY-001): отказ без изменения состояния.
                return PaymentResponse(request.requestId, PaymentResult.REJECTED_INSUFFICIENT_FUNDS, balance,
                    "insufficient funds")
            }

            balances[accountId] = balance - request.amount
            return PaymentResponse(request.requestId, PaymentResult.PROCESSED, balance - request.amount)
                .also { processedResults[request.requestId] = it }
        }
    }

    fun balanceOf(accountId: String): Int? = balances[accountId]
}