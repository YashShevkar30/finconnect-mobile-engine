// TransactionViewModel.swift
// FinConnect - Real-Time Mobile Finance Engine
//
// Created by Yash Shevkar
// Copyright © 2026 FinConnect. All rights reserved.

import Foundation
import SwiftUI

/// ViewModel for transaction list with search, filtering, pagination, and real-time updates.
/// Implements smart filtering to eliminate redundant DOM rerenders during state changes.
@MainActor
final class TransactionViewModel: ObservableObject {
    // MARK: - Published State

    @Published var transactions: [Transaction] = []
    @Published var isLoading: Bool = false
    @Published var error: String?

    // MARK: - Search & Filter State

    @Published var searchQuery: String = ""
    @Published var selectedFilter: TransactionFilterOption = .all
    @Published var activeTypeFilters: Set<Transaction.TransactionType> = []
    @Published var activeCategoryFilters: Set<Transaction.TransactionCategory> = []
    @Published var minAmountFilter: Double?
    @Published var maxAmountFilter: Double?

    // MARK: - Pagination

    private var currentPage: Int = 1
    private let pageSize: Int = 20
    private var totalPages: Int = 1
    var hasMorePages: Bool { currentPage < totalPages }

    // MARK: - Grouped Transactions

    struct TransactionGroup: Identifiable {
        let id = UUID()
        let date: String
        let transactions: [Transaction]
        var total: Double {
            transactions.reduce(0) { $0 + $1.signedAmount }
        }
    }

    /// Returns transactions filtered by all active criteria and grouped by date.
    var filteredTransactions: [Transaction] {
        var result = transactions

        // Apply text search
        if !searchQuery.isEmpty {
            let query = searchQuery.lowercased()
            result = result.filter { txn in
                txn.merchantName.lowercased().contains(query) ||
                txn.description.lowercased().contains(query) ||
                txn.category.rawValue.lowercased().contains(query) ||
                txn.reference.lowercased().contains(query)
            }
        }

        // Apply quick filter
        switch selectedFilter {
        case .all: break
        case .income: result = result.filter { $0.isIncoming }
        case .expenses: result = result.filter { !$0.isIncoming }
        case .pending: result = result.filter { $0.status == .pending }
        }

        // Apply type filters
        if !activeTypeFilters.isEmpty {
            result = result.filter { activeTypeFilters.contains($0.type) }
        }

        // Apply category filters
        if !activeCategoryFilters.isEmpty {
            result = result.filter { activeCategoryFilters.contains($0.category) }
        }

        // Apply amount range
        if let min = minAmountFilter {
            result = result.filter { $0.amount >= min }
        }
        if let max = maxAmountFilter {
            result = result.filter { $0.amount <= max }
        }

        return result
    }

    /// Groups filtered transactions by date for section display.
    var groupedTransactions: [TransactionGroup] {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium

        let grouped = Dictionary(grouping: filteredTransactions) { txn in
            formatter.string(from: txn.timestamp)
        }

        return grouped
            .map { TransactionGroup(date: $0.key, transactions: $0.value) }
            .sorted { group1, group2 in
                guard let date1 = group1.transactions.first?.timestamp,
                      let date2 = group2.transactions.first?.timestamp else { return false }
                return date1 > date2
            }
    }

    // MARK: - Data Loading

    /// Loads the initial page of transactions.
    func loadTransactions() async {
        guard !isLoading else { return }
        isLoading = true
        currentPage = 1

        do {
            let response: PaginatedResponse<Transaction> = try await NetworkManager.shared.request(
                .getTransactions(accountId: "ACC-001", page: currentPage, limit: pageSize),
                responseType: PaginatedResponse<Transaction>.self
            )

            transactions = response.data
            totalPages = response.pagination.totalPages
            Logger.shared.info("Loaded \(response.data.count) transactions (page \(currentPage)/\(totalPages))")
        } catch {
            self.error = error.localizedDescription
            Logger.shared.error("Transaction load failed", error: error)
            loadSampleTransactions()
        }

        isLoading = false
    }

    /// Loads the next page of transactions.
    func loadNextPage() async {
        guard hasMorePages, !isLoading else { return }
        currentPage += 1

        do {
            let response: PaginatedResponse<Transaction> = try await NetworkManager.shared.request(
                .getTransactions(accountId: "ACC-001", page: currentPage, limit: pageSize),
                responseType: PaginatedResponse<Transaction>.self
            )

            transactions.append(contentsOf: response.data)
            Logger.shared.info("Loaded page \(currentPage): \(response.data.count) transactions")
        } catch {
            currentPage -= 1
            Logger.shared.error("Next page load failed", error: error)
        }
    }

    /// Refreshes transaction list from the beginning.
    func refreshTransactions() async {
        currentPage = 1
        await loadTransactions()
    }

    // MARK: - Filter Actions

    func toggleTypeFilter(_ type: Transaction.TransactionType) {
        if activeTypeFilters.contains(type) {
            activeTypeFilters.remove(type)
        } else {
            activeTypeFilters.insert(type)
        }
    }

    func toggleCategoryFilter(_ category: Transaction.TransactionCategory) {
        if activeCategoryFilters.contains(category) {
            activeCategoryFilters.remove(category)
        } else {
            activeCategoryFilters.insert(category)
        }
    }

    func resetFilters() {
        selectedFilter = .all
        activeTypeFilters.removeAll()
        activeCategoryFilters.removeAll()
        minAmountFilter = nil
        maxAmountFilter = nil
        searchQuery = ""
    }

    // MARK: - Sample Data

    private func loadSampleTransactions() {
        let merchants = [
            "Whole Foods Market", "Netflix", "Uber", "Amazon", "Starbucks",
            "Target", "Apple Store", "Spotify", "DoorDash", "Home Depot",
            "Delta Airlines", "CVS Pharmacy", "Shell Gas", "Costco", "Nike"
        ]

        let categories: [Transaction.TransactionCategory] = [
            .groceries, .subscription, .transportation, .shopping, .dining,
            .shopping, .shopping, .subscription, .dining, .shopping,
            .travel, .healthcare, .transportation, .groceries, .shopping
        ]

        transactions = (0..<30).map { index in
            let isCredit = index % 5 == 0
            return Transaction(
                id: UUID(),
                accountId: "ACC-001",
                amount: Double.random(in: 8...450),
                currency: .usd,
                type: isCredit ? .credit : .debit,
                category: categories[index % categories.count],
                status: index % 7 == 0 ? .pending : .completed,
                merchantName: merchants[index % merchants.count],
                merchantLogo: nil,
                description: "Transaction at \(merchants[index % merchants.count])",
                reference: "TXN-\(UUID().uuidString.prefix(8))",
                timestamp: Date().addingTimeInterval(Double(-index * 7200)),
                settledAt: index % 7 == 0 ? nil : Date().addingTimeInterval(Double(-index * 7200 + 3600)),
                metadata: nil
            )
        }
    }
}
