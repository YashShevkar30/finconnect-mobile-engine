// Transaction.swift
// FinConnect - Real-Time Mobile Finance Engine
//
// Created by Yash Shevkar
// Copyright © 2026 FinConnect. All rights reserved.

import Foundation

/// Represents a single financial transaction within the FinConnect system.
/// Supports encoding/decoding for API communication and local persistence.
public struct Transaction: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public let accountId: String
    public let amount: Double
    public let currency: CurrencyCode
    public let type: TransactionType
    public let category: TransactionCategory
    public let status: TransactionStatus
    public let merchantName: String
    public let merchantLogo: String?
    public let description: String
    public let reference: String
    public let timestamp: Date
    public let settledAt: Date?
    public let metadata: TransactionMetadata?

    // MARK: - Nested Types

    public enum TransactionType: String, Codable, CaseIterable, Sendable {
        case debit = "DEBIT"
        case credit = "CREDIT"
        case transfer = "TRANSFER"
        case refund = "REFUND"
        case fee = "FEE"
        case interest = "INTEREST"
        case adjustment = "ADJUSTMENT"
    }

    public enum TransactionCategory: String, Codable, CaseIterable, Sendable {
        case groceries = "GROCERIES"
        case dining = "DINING"
        case transportation = "TRANSPORTATION"
        case utilities = "UTILITIES"
        case entertainment = "ENTERTAINMENT"
        case healthcare = "HEALTHCARE"
        case shopping = "SHOPPING"
        case travel = "TRAVEL"
        case education = "EDUCATION"
        case salary = "SALARY"
        case investment = "INVESTMENT"
        case insurance = "INSURANCE"
        case subscription = "SUBSCRIPTION"
        case other = "OTHER"

        /// SF Symbol icon name for each category.
        public var iconName: String {
            switch self {
            case .groceries: return "cart.fill"
            case .dining: return "fork.knife"
            case .transportation: return "car.fill"
            case .utilities: return "bolt.fill"
            case .entertainment: return "tv.fill"
            case .healthcare: return "heart.fill"
            case .shopping: return "bag.fill"
            case .travel: return "airplane"
            case .education: return "book.fill"
            case .salary: return "banknote.fill"
            case .investment: return "chart.line.uptrend.xyaxis"
            case .insurance: return "shield.fill"
            case .subscription: return "arrow.clockwise"
            case .other: return "questionmark.circle.fill"
            }
        }

        /// Display color for each category.
        public var colorHex: String {
            switch self {
            case .groceries: return "#4CAF50"
            case .dining: return "#FF9800"
            case .transportation: return "#2196F3"
            case .utilities: return "#FFC107"
            case .entertainment: return "#9C27B0"
            case .healthcare: return "#E91E63"
            case .shopping: return "#00BCD4"
            case .travel: return "#3F51B5"
            case .education: return "#795548"
            case .salary: return "#8BC34A"
            case .investment: return "#009688"
            case .insurance: return "#607D8B"
            case .subscription: return "#FF5722"
            case .other: return "#9E9E9E"
            }
        }
    }

    public enum TransactionStatus: String, Codable, Sendable {
        case pending = "PENDING"
        case completed = "COMPLETED"
        case failed = "FAILED"
        case cancelled = "CANCELLED"
        case reversed = "REVERSED"
    }

    public enum CurrencyCode: String, Codable, CaseIterable, Sendable {
        case usd = "USD"
        case eur = "EUR"
        case gbp = "GBP"
        case jpy = "JPY"
        case cad = "CAD"
        case aud = "AUD"
        case inr = "INR"
    }

    // MARK: - Metadata

    public struct TransactionMetadata: Codable, Hashable, Sendable {
        public let location: GeoLocation?
        public let device: String?
        public let ipAddress: String?
        public let channel: String?
        public let tags: [String]?

        public struct GeoLocation: Codable, Hashable, Sendable {
            public let latitude: Double
            public let longitude: Double
            public let city: String?
            public let country: String?
        }
    }

    // MARK: - Computed Properties

    /// Returns true if the transaction adds funds to the account.
    public var isIncoming: Bool {
        return type == .credit || type == .refund || type == .interest
    }

    /// Returns the signed amount (negative for debits).
    public var signedAmount: Double {
        return isIncoming ? amount : -amount
    }

    /// Returns a formatted amount string with sign.
    public var formattedAmount: String {
        let prefix = isIncoming ? "+" : "-"
        return "\(prefix)\(amount.asCurrency(code: currency.rawValue))"
    }
}

// MARK: - Transaction Extensions

extension Transaction {
    /// Creates a sample transaction for previews and testing.
    static func sample(
        type: TransactionType = .debit,
        category: TransactionCategory = .shopping,
        amount: Double = 42.99
    ) -> Transaction {
        Transaction(
            id: UUID(),
            accountId: "ACC-001",
            amount: amount,
            currency: .usd,
            type: type,
            category: category,
            status: .completed,
            merchantName: "Sample Merchant",
            merchantLogo: nil,
            description: "Sample transaction",
            reference: "TXN-\(UUID().uuidString.prefix(8))",
            timestamp: Date(),
            settledAt: Date(),
            metadata: nil
        )
    }
}

// MARK: - Transaction Collection Extensions

extension Array where Element == Transaction {
    /// Calculates total balance from all transactions.
    var totalBalance: Double {
        reduce(0) { $0 + $1.signedAmount }
    }

    /// Groups transactions by date.
    var groupedByDate: [String: [Transaction]] {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return Dictionary(grouping: self) { formatter.string(from: $0.timestamp) }
    }

    /// Filters to only completed transactions.
    var completed: [Transaction] {
        filter { $0.status == .completed }
    }

    /// Returns spending breakdown by category.
    var categoryBreakdown: [Transaction.TransactionCategory: Double] {
        var breakdown: [Transaction.TransactionCategory: Double] = [:]
        for transaction in self where !transaction.isIncoming {
            breakdown[transaction.category, default: 0] += transaction.amount
        }
        return breakdown
    }
}
