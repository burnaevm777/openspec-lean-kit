package com.example.billing.controller

import com.example.billing.model.PaymentRequest
import com.example.billing.model.PaymentResponse
import com.example.billing.service.PaymentService
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RestController

@RestController
@RequestMapping("/accounts")
class AccountController(private val payments: PaymentService) {

    @PostMapping("/{accountId}/balance/{initial}")
    fun openAccount(@PathVariable accountId: String, @PathVariable initial: Int): Int =
        payments.openAccount(accountId, initial)

    @GetMapping("/{accountId}/balance")
    fun balance(@PathVariable accountId: String): Int =
        payments.balanceOf(accountId)
            ?: throw IllegalArgumentException("account $accountId not found")

    @PostMapping("/{accountId}/payments")
    fun pay(@PathVariable accountId: String, @RequestBody request: PaymentRequest): PaymentResponse =
        payments.process(accountId, request)
}