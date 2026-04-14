// DashboardViewModel.swift
// FinConnect - Real-Time Mobile Finance Engine
//
// Created by Yash Shevkar
// Copyright © 2026 FinConnect. All rights reserved.

import Foundation
import SwiftUI

/// ViewModel managing dashboard data flow with optimized state updates.
/// Handles account loading, transaction fetching, and spending analysis.
@MainActor
final class DashboardViewModel: ObservableObject {
    // MARK: - Published State

    @Published var accounts: [Account] = []
    @Published var recentTransactions: [Transaction] = []
    @Published var topCategories: [CategorySpending] = []
    @Published var monthlySpending: Double = 0
    @Published var monthlyIncome: Double = 0
    @Published var monthlyExpense: Double = 0
    @Published var isLoading: Bool = false
    @Published var error: String?

    // MARK: - User Info

    var userName: String { "Yash" }
    var userInitials: String { "YS" }

    var greetingMessage: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good Morning,"
        case 12..<17: return "Good Afternoon,"
        case 17..<21: return "Good Evening,"
        default: return "Good Night,"
        }
    }

    // MARK: - Data Types

    struct CategorySpending: Identifiable {
        let id = UUID()
        let category: Transaction.TransactionCategory
        let amount: Double
        let percentage: Double
    }

    // MARK: - Data Loading

    /// Loads all dashboard data concurrently.
    func loadDashboard() async {
        guard !isLoading else { return }
        isLoading = true
        error = nil

        do {
            // Load accounts and transactions concurrently
            async let accountsTask = loadAccounts()
            async let transactionsTask = loadRecentTransactions()

            accounts = try await accountsTask
            recentTransactions = try await transactionsTask

            // Calculate spending metrics
            calculateSpendingMetrics()

            Logger.shared.info("Dashboard loaded: \(accounts.count) accounts, \(recentTransactions.count) transactions")
        } catch {
            self.error = error.localizedDescription
            Logger.shared.error("Dashboard load failed", error: error)

            // Load sample data for demonstration
            loadSampleData()
        }

        isLoading = false
    }

    /// Refreshes all dashboard data.
    func refreshData() async {
        await loadDashboard()
    }

    // MARK: - Private Loading

    private func loadAccounts() async throws -> [Account] {
        let response: APIResponse<[Account]> = try await NetworkManager.shared.request(
            .getAccounts,
            responseType: APIResponse<[Account]>.self
        )
        return response.data
    }

    private func loadRecentTransactions() async throws -> [Transaction] {
        guard let accountId = accounts.first?.id ?? Optional("ACC-001") else {
            return []
        }

        let response: PaginatedResponse<Transaction> = try await NetworkManager.shared.request(
            .getTransactions(accountId: accountId, page: 1, limit: 10),
            responseType: PaginatedResponse<Transaction>.self
        )
        return response.data
    }

    // MARK: - Analytics

    private func calculateSpendingMetrics() {
        let expenses = recentTransactions.filter { !$0.isIncoming }
        let income = recentTransactions.filter { $0.isIncoming }

        monthlyExpense = expenses.reduce(0) { $0 + $1.amount }
        monthlyIncome = income.reduce(0) { $0 + $1.amount }
        monthlySpending = monthlyExpense

        // Calculate category breakdown
        let breakdown = recentTransactions.categoryBreakdown
        let totalSpending = breakdown.values.reduce(0, +)

        topCategories = breakdown
            .sorted { $0.value > $1.value }
            .prefix(5)
            .map { category, amount in
                CategorySpending(
                    category: category,
                    amount: amount,
                    percentage: totalSpending > 0 ? (amount / totalSpending) * 100 : 0
                )
            }
    }

    // MARK: - Sample Data

    private func loadSampleData() {
        accounts = [
            .sample(type: .checking),
            .sample(type: .savings),
            .sample(type: .creditCard)
        ]

        let categories: [Transaction.TransactionCategory] = [
            .groceries, .dining, .transportation, .entertainment, .shopping,
            .utilities, .healthcare, .subscription
        ]

        recentTransactions = (0..<15).map { index in
            Transaction.sample(
                type: index % 4 == 0 ? .credit : .debit,
                category: categories[index % categories.count],
                amount: Double.random(in: 5...250)
            )
        }

        calculateSpendingMetrics()
    }
}
