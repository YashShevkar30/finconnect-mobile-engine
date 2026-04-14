// Account.swift
// FinConnect - Real-Time Mobile Finance Engine
//
// Created by Yash Shevkar
// Copyright © 2026 FinConnect. All rights reserved.

import Foundation

/// Represents a financial account with balance tracking and account metadata.
public struct Account: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let userId: String
    public let accountNumber: String
    public let routingNumber: String?
    public let name: String
    public let type: AccountType
    public let status: AccountStatus
    public var balance: Balance
    public let institution: Institution
    public let createdAt: Date
    public let updatedAt: Date

    // MARK: - Nested Types

    public enum AccountType: String, Codable, CaseIterable, Sendable {
        case checking = "CHECKING"
        case savings = "SAVINGS"
        case creditCard = "CREDIT_CARD"
        case investment = "INVESTMENT"
        case loan = "LOAN"
        case mortgage = "MORTGAGE"

        public var displayName: String {
            switch self {
            case .checking: return "Checking"
            case .savings: return "Savings"
            case .creditCard: return "Credit Card"
            case .investment: return "Investment"
            case .loan: return "Loan"
            case .mortgage: return "Mortgage"
            }
        }

        public var iconName: String {
            switch self {
            case .checking: return "building.columns.fill"
            case .savings: return "banknote.fill"
            case .creditCard: return "creditcard.fill"
            case .investment: return "chart.line.uptrend.xyaxis"
            case .loan: return "percent"
            case .mortgage: return "house.fill"
            }
        }
    }

    public enum AccountStatus: String, Codable, Sendable {
        case active = "ACTIVE"
        case inactive = "INACTIVE"
        case frozen = "FROZEN"
        case closed = "CLOSED"
    }

    // MARK: - Balance

    public struct Balance: Codable, Hashable, Sendable {
        public let available: Double
        public let current: Double
        public let pending: Double
        public let currency: Transaction.CurrencyCode
        public let lastUpdated: Date

        /// Net available balance after pending transactions.
        public var effectiveBalance: Double {
            return available - pending
        }

        public var formattedAvailable: String {
            available.asCurrency(code: currency.rawValue)
        }

        public var formattedCurrent: String {
            current.asCurrency(code: currency.rawValue)
        }
    }

    // MARK: - Institution

    public struct Institution: Codable, Hashable, Sendable {
        public let id: String
        public let name: String
        public let logoURL: String?
        public let primaryColor: String?
    }

    // MARK: - Computed Properties

    /// Returns masked account number for display (e.g., ••••1234).
    public var maskedAccountNumber: String {
        accountNumber.masked
    }

    /// Determines if the account is a liability (credit card, loan, mortgage).
    public var isLiability: Bool {
        return type == .creditCard || type == .loan || type == .mortgage
    }
}

// MARK: - Account Extensions

extension Account {
    /// Creates a sample account for previews and testing.
    static func sample(type: AccountType = .checking) -> Account {
        Account(
            id: "ACC-\(UUID().uuidString.prefix(8))",
            userId: "USR-001",
            accountNumber: "1234567890",
            routingNumber: "021000021",
            name: "\(type.displayName) Account",
            type: type,
            status: .active,
            balance: Balance(
                available: 12450.75,
                current: 12850.00,
                pending: 399.25,
                currency: .usd,
                lastUpdated: Date()
            ),
            institution: Institution(
                id: "INST-001",
                name: "FinConnect Bank",
                logoURL: nil,
                primaryColor: "#3366FF"
            ),
            createdAt: Date().addingTimeInterval(-86400 * 365),
            updatedAt: Date()
        )
    }
}
