package com.example.billing.service

import com.example.billing.model.PaymentRequest
import com.example.billing.model.PaymentResult
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertNotNull
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test

/**
 * Юнит-тесты поведения BILLING-PAY-001..003.
 *
 * Свойства INV-PAY-001 и INV-PAY-002 дополнительно доказаны в Lean
 * (verification/Billing.lean) — тесты здесь фиксируют прикладной уровень:
 * коды результатов и REST-семантику, а не сами инварианты.
 */
class PaymentServiceTest {

    private lateinit var service: PaymentService

    @BeforeEach
    fun setUp() {
        service = PaymentService()
        service.openAccount("acc-1", 100)
    }

    @Test
    fun `happy path decreases balance`() {
        val response = service.process("acc-1", PaymentRequest("req-1", 30))
        assertEquals(PaymentResult.PROCESSED, response.result)
        assertEquals(70, response.balance)
        assertEquals(70, service.balanceOf("acc-1"))
    }

    @Test
    fun `BILLING-PAY-001 payment exceeding balance is rejected without state change`() {
        val response = service.process("acc-1", PaymentRequest("req-2", 150))
        assertEquals(PaymentResult.REJECTED_INSUFFICIENT_FUNDS, response.result)
        assertEquals(100, service.balanceOf("acc-1"))
    }

    @Test
    fun `BILLING-PAY-001 balance never goes negative after repeated payments`() {
        service.process("acc-1", PaymentRequest("req-a", 60))
        service.process("acc-1", PaymentRequest("req-b", 60))
        assertEquals(40, service.balanceOf("acc-1"))
    }

    @Test
    fun `BILLING-PAY-002 duplicate requestId returns prior result and does not change state`() {
        val first = service.process("acc-1", PaymentRequest("req-dup", 25))
        val second = service.process("acc-1", PaymentRequest("req-dup", 25))

        assertEquals(PaymentResult.PROCESSED, first.result)
        assertEquals(PaymentResult.PROCESSED, second.result)
        assertEquals("duplicate", second.message)
        assertEquals(75, service.balanceOf("acc-1"))
    }

    @Test
    fun `duplicate requestId with different amount is still a duplicate`() {
        service.process("acc-1", PaymentRequest("req-d2", 25))
        val second = service.process("acc-1", PaymentRequest("req-d2", 999))

        assertEquals(PaymentResult.PROCESSED, second.result)
        assertEquals("duplicate", second.message)
        assertEquals(75, service.balanceOf("acc-1"))
    }

    @Test
    fun `rejected requestId is not remembered, retry recalculates`() {
        val rejected = service.process("acc-1", PaymentRequest("req-r", 150))
        assertEquals(PaymentResult.REJECTED_INSUFFICIENT_FUNDS, rejected.result)

        // В Lean-модели отказ не добавляет requestId в processed,
        // поэтому повтор пересчитывается — код должен вести себя так же.
        val retry = service.process("acc-1", PaymentRequest("req-r", 50))
        assertEquals(PaymentResult.PROCESSED, retry.result)
        assertEquals(50, service.balanceOf("acc-1"))
    }

    @Test
    fun `BILLING-PAY-003 non-positive amount is rejected`() {
        assertEquals(
            PaymentResult.REJECTED_NON_POSITIVE_AMOUNT,
            service.process("acc-1", PaymentRequest("req-zero", 0)).result,
        )
    }

    @Test
    fun `unknown account is rejected`() {
        val response = service.process("acc-404", PaymentRequest("req-x", 10))
        assertNotNull(response)
        assertEquals(PaymentResult.REJECTED_INSUFFICIENT_FUNDS, response.result)
    }
}