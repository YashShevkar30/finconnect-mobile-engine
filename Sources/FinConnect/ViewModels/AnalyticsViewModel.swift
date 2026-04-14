// AnalyticsViewModel.swift
// FinConnect - Real-Time Mobile Finance Engine
//
// Created by Yash Shevkar
// Copyright © 2026 FinConnect. All rights reserved.

import Foundation

/// ViewModel for analytics dashboard managing spending trends and category data.
@MainActor
final class AnalyticsViewModel: ObservableObject {
    // MARK: - Published State

    @Published var totalSpending: Double = 0
    @Published var totalIncome: Double = 0
    @Published var spendingTrend: Double = 0
    @Published var averageDailySpending: Double = 0
    @Published var transactionCount: Int = 0
    @Published var largestTransaction: Double = 0
    @Published var dailySpending: [Double] = []
    @Published var categoryData: [CategoryItem] = []
    @Published var insights: [Insight] = []
    @Published var isLoading: Bool = false

    // MARK: - Types

    struct CategoryItem {
        let category: Transaction.TransactionCategory
        let amount: Double
        let percentage: Double
        let transactionCount: Int
    }

    struct Insight {
        let title: String
        let description: String
        let icon: String
        let isPositive: Bool
    }

    // MARK: - Data Loading

    func loadAnalytics(period: AnalyticsPeriod) async {
        isLoading = true

        do {
            let response: APIResponse<SpendingAnalyticsResponse> = try await NetworkManager.shared.request(
                .getSpendingAnalytics(accountId: "ACC-001", period: .init(rawValue: period.rawValue)!),
                responseType: APIResponse<SpendingAnalyticsResponse>.self
            )
            applyResponse(response.data)
        } catch {
            Logger.shared.error("Analytics load failed", error: error)
            loadSampleAnalytics(period: period)
        }

        isLoading = false
    }

    // MARK: - Response Processing

    struct SpendingAnalyticsResponse: Decodable {
        let totalSpending: Double
        let totalIncome: Double
        let trend: Double
        let dailyBreakdown: [Double]
    }

    private func applyResponse(_ response: SpendingAnalyticsResponse) {
        totalSpending = response.totalSpending
        totalIncome = response.totalIncome
        spendingTrend = response.trend
        dailySpending = response.dailyBreakdown
    }

    // MARK: - Sample Data

    private func loadSampleAnalytics(period: AnalyticsPeriod) {
        let days: Int
        switch period {
        case .week: days = 7
        case .month: days = 30
        case .quarter: days = 90
        case .year: days = 365
        }

        totalSpending = Double.random(in: 2000...8000)
        totalIncome = totalSpending * Double.random(in: 1.1...1.5)
        spendingTrend = Double.random(in: -15...15)
        averageDailySpending = totalSpending / Double(days)
        transactionCount = Int.random(in: 50...300)
        largestTransaction = Double.random(in: 200...1500)

        dailySpending = (0..<min(days, 30)).map { _ in
            Double.random(in: 20...300)
        }

        let categories: [(Transaction.TransactionCategory, Double)] = [
            (.groceries, 24.5), (.dining, 18.2), (.transportation, 15.8),
            (.shopping, 12.3), (.entertainment, 10.1), (.utilities, 8.7),
            (.healthcare, 5.9), (.subscription, 4.5)
        ]

        categoryData = categories.map { cat, pct in
            CategoryItem(
                category: cat,
                amount: totalSpending * pct / 100,
                percentage: pct,
                transactionCount: Int.random(in: 5...40)
            )
        }

        insights = [
            Insight(
                title: "Dining spending down 12%",
                description: "You spent less on dining out compared to last month.",
                icon: "arrow.down.circle.fill",
                isPositive: true
            ),
            Insight(
                title: "Subscription costs rising",
                description: "Your subscription expenses have increased by $24 this period.",
                icon: "exclamationmark.triangle.fill",
                isPositive: false
            ),
            Insight(
                title: "Savings goal on track",
                description: "You're saving 18% of your income this month.",
                icon: "checkmark.circle.fill",
                isPositive: true
            )
        ]
    }
}
