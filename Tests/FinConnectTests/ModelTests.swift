// ModelTests.swift
// FinConnect - Real-Time Mobile Finance Engine
//
// Created by Yash Shevkar
// Copyright © 2026 FinConnect. All rights reserved.

import XCTest
@testable import FinConnect

/// Test suite for data models: Transaction, Account, User, and FinancialRequest.
final class ModelTests: XCTestCase {

    // MARK: - Transaction Tests

    func testTransactionSampleCreation() {
        let transaction = Transaction.sample()

        XCTAssertNotNil(transaction.id)
        XCTAssertEqual(transaction.accountId, "ACC-001")
        XCTAssertEqual(transaction.type, .debit)
        XCTAssertEqual(transaction.status, .completed)
    }

    func testTransactionIsIncoming() {
        let credit = Transaction.sample(type: .credit)
        let debit = Transaction.sample(type: .debit)
        let refund = Transaction.sample(type: .refund)

        XCTAssertTrue(credit.isIncoming)
        XCTAssertFalse(debit.isIncoming)
        XCTAssertTrue(refund.isIncoming)
    }

    func testTransactionSignedAmount() {
        let credit = Transaction.sample(type: .credit, amount: 100)
        let debit = Transaction.sample(type: .debit, amount: 50)

        XCTAssertEqual(credit.signedAmount, 100)
        XCTAssertEqual(debit.signedAmount, -50)
    }

    func testTransactionFormattedAmount() {
        let credit = Transaction.sample(type: .credit, amount: 42.99)
        let debit = Transaction.sample(type: .debit, amount: 42.99)

        XCTAssertTrue(credit.formattedAmount.contains("+"))
        XCTAssertTrue(debit.formattedAmount.contains("-"))
    }

    func testTransactionCategoryIcons() {
        for category in Transaction.TransactionCategory.allCases {
            XCTAssertFalse(category.iconName.isEmpty, "\(category) should have an icon")
            XCTAssertFalse(category.colorHex.isEmpty, "\(category) should have a color")
        }
    }

    func testTransactionCollectionTotalBalance() {
        let transactions = [
            Transaction.sample(type: .credit, amount: 1000),
            Transaction.sample(type: .debit, amount: 300),
            Transaction.sample(type: .debit, amount: 200),
        ]

        let balance = transactions.totalBalance
        XCTAssertEqual(balance, 500, accuracy: 0.01)
    }

    func testTransactionCollectionCompleted() {
        let transactions = [
            Transaction.sample(type: .debit),
            Transaction.sample(type: .credit),
        ]

        let completed = transactions.completed
        XCTAssertEqual(completed.count, 2)
    }

    func testTransactionCollectionCategoryBreakdown() {
        let transactions = [
            Transaction.sample(type: .debit, category: .groceries, amount: 50),
            Transaction.sample(type: .debit, category: .groceries, amount: 30),
            Transaction.sample(type: .debit, category: .dining, amount: 25),
        ]

        let breakdown = transactions.categoryBreakdown
        XCTAssertEqual(breakdown[.groceries], 80, accuracy: 0.01)
        XCTAssertEqual(breakdown[.dining], 25, accuracy: 0.01)
    }

    // MARK: - Account Tests

    func testAccountSampleCreation() {
        let account = Account.sample(type: .checking)

        XCTAssertEqual(account.type, .checking)
        XCTAssertEqual(account.status, .active)
        XCTAssertEqual(account.type.displayName, "Checking")
    }

    func testAccountMaskedNumber() {
        let account = Account.sample()

        XCTAssertTrue(account.maskedAccountNumber.contains("•"))
        XCTAssertTrue(account.maskedAccountNumber.hasSuffix("7890"))
    }

    func testAccountIsLiability() {
        XCTAssertTrue(Account.sample(type: .creditCard).isLiability)
        XCTAssertTrue(Account.sample(type: .loan).isLiability)
        XCTAssertTrue(Account.sample(type: .mortgage).isLiability)
        XCTAssertFalse(Account.sample(type: .checking).isLiability)
        XCTAssertFalse(Account.sample(type: .savings).isLiability)
    }

    func testAccountTypeIcons() {
        for type in Account.AccountType.allCases {
            XCTAssertFalse(type.iconName.isEmpty, "\(type) should have an icon")
            XCTAssertFalse(type.displayName.isEmpty, "\(type) should have a display name")
        }
    }

    func testBalanceEffectiveCalculation() {
        let account = Account.sample()
        let effective = account.balance.effectiveBalance

        XCTAssertEqual(
            effective,
            account.balance.available - account.balance.pending,
            accuracy: 0.01
        )
    }

    // MARK: - User Tests

    func testUserSampleCreation() {
        let user = User.sample

        XCTAssertEqual(user.firstName, "Yash")
        XCTAssertEqual(user.lastName, "Shevkar")
        XCTAssertEqual(user.fullName, "Yash Shevkar")
        XCTAssertEqual(user.initials, "YS")
    }

    func testUserPreferences() {
        let user = User.sample

        XCTAssertTrue(user.preferences.notificationsEnabled)
        XCTAssertTrue(user.preferences.biometricAuthEnabled)
        XCTAssertEqual(user.preferences.defaultCurrency, .usd)
    }

    func testUserSecurity() {
        let user = User.sample

        XCTAssertTrue(user.security.twoFactorEnabled)
        XCTAssertEqual(user.security.twoFactorMethod, .biometric)
        XCTAssertFalse(user.security.trustedDevices.isEmpty)
    }

    // MARK: - FinancialRequest Tests

    func testRequestPriorityComparison() {
        XCTAssertTrue(FinancialRequest.RequestPriority.low < .normal)
        XCTAssertTrue(FinancialRequest.RequestPriority.normal < .high)
        XCTAssertTrue(FinancialRequest.RequestPriority.high < .critical)
    }

    func testRequestStatusTerminal() {
        XCTAssertTrue(FinancialRequest.RequestStatus.completed.isTerminal)
        XCTAssertTrue(FinancialRequest.RequestStatus.failed.isTerminal)
        XCTAssertTrue(FinancialRequest.RequestStatus.timedOut.isTerminal)
        XCTAssertFalse(FinancialRequest.RequestStatus.queued.isTerminal)
        XCTAssertFalse(FinancialRequest.RequestStatus.processing.isTerminal)
    }

    func testRequestPipelineMetricsSLA() {
        let withinSLA = RequestPipelineMetrics(
            totalRequests: 1000, completedRequests: 998, failedRequests: 2,
            averageLatencyMs: 45, p95LatencyMs: 120, p99LatencyMs: 180,
            throughputPerSecond: 450, encryptedPayloadSizeBytes: 1024000,
            windowStart: Date(), windowEnd: Date()
        )

        let outsideSLA = RequestPipelineMetrics(
            totalRequests: 1000, completedRequests: 990, failedRequests: 10,
            averageLatencyMs: 150, p95LatencyMs: 350, p99LatencyMs: 500,
            throughputPerSecond: 200, encryptedPayloadSizeBytes: 1024000,
            windowStart: Date(), windowEnd: Date()
        )

        XCTAssertTrue(withinSLA.isWithinSLA)
        XCTAssertFalse(outsideSLA.isWithinSLA)
    }

    func testPipelineSuccessRate() {
        let metrics = RequestPipelineMetrics(
            totalRequests: 200, completedRequests: 190, failedRequests: 10,
            averageLatencyMs: 50, p95LatencyMs: 100, p99LatencyMs: 150,
            throughputPerSecond: 100, encryptedPayloadSizeBytes: 512000,
            windowStart: Date(), windowEnd: Date()
        )

        XCTAssertEqual(metrics.successRate, 95.0, accuracy: 0.01)
        XCTAssertEqual(metrics.failureRate, 5.0, accuracy: 0.01)
    }

    // MARK: - Extension Tests

    func testDoubleAsCurrency() {
        let amount = 1234.56
        let formatted = amount.asCurrency()

        XCTAssertTrue(formatted.contains("1,234.56") || formatted.contains("1234.56"))
    }

    func testDoubleCompactFormatted() {
        XCTAssertEqual((1_500_000.0).compactFormatted, "1.5M")
        XCTAssertEqual((2_500.0).compactFormatted, "2.5K")
        XCTAssertEqual((500.0).compactFormatted, "500.00")
    }

    func testStringMasked() {
        XCTAssertEqual("1234567890".masked, "••••••7890")
        XCTAssertEqual("12".masked, "••")
    }

    func testStringIsValidEmail() {
        XCTAssertTrue("test@example.com".isValidEmail)
        XCTAssertTrue("user.name+tag@domain.co".isValidEmail)
        XCTAssertFalse("invalid".isValidEmail)
        XCTAssertFalse("@domain.com".isValidEmail)
    }

    func testDateRelativeTimeString() {
        let now = Date()
        let relative = now.relativeTimeString

        XCTAssertFalse(relative.isEmpty)
    }

    func testDataHexString() {
        let data = Data([0xDE, 0xAD, 0xBE, 0xEF])
        XCTAssertEqual(data.hexString, "deadbeef")
    }

    func testDataFromHexString() {
        let data = Data(hexString: "deadbeef")
        XCTAssertNotNil(data)
        XCTAssertEqual(data?.count, 4)
        XCTAssertEqual(data?[0], 0xDE)
    }
}
