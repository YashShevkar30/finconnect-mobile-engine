// AnalyticsView.swift
// FinConnect - Real-Time Mobile Finance Engine
//
// Created by Yash Shevkar
// Copyright © 2026 FinConnect. All rights reserved.

import SwiftUI

/// Analytics dashboard displaying spending trends, category breakdowns, and cash flow forecasts.
struct AnalyticsView: View {
    @StateObject private var viewModel = AnalyticsViewModel()
    @State private var selectedPeriod: AnalyticsPeriod = .month

    var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {
                    // Period Selector
                    periodSelector

                    // Total Spending Summary
                    spendingSummaryCard

                    // Spending Trend Chart
                    spendingTrendChart

                    // Category Breakdown
                    categoryBreakdownSection

                    // Monthly Comparison
                    monthlyComparisonCard

                    // Insights
                    insightsSection
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            .background(Color.finBackground.ignoresSafeArea())
            .navigationTitle("Analytics")
            .task {
                await viewModel.loadAnalytics(period: selectedPeriod)
            }
        }
    }

    // MARK: - Period Selector

    private var periodSelector: some View {
        HStack(spacing: 0) {
            ForEach(AnalyticsPeriod.allCases, id: \.self) { period in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedPeriod = period
                    }
                    Task { await viewModel.loadAnalytics(period: period) }
                }) {
                    Text(period.displayName)
                        .font(.caption)
                        .fontWeight(selectedPeriod == period ? .bold : .regular)
                        .foregroundColor(selectedPeriod == period ? .white : .secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            selectedPeriod == period
                                ? AnyShapeStyle(
                                    LinearGradient(
                                        colors: [.finPrimary, .finSecondary],
                                        startPoint: .leading, endPoint: .trailing
                                    )
                                )
                                : AnyShapeStyle(Color.clear)
                        )
                        .cornerRadius(8)
                }
            }
        }
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }

    // MARK: - Spending Summary

    private var spendingSummaryCard: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total Spending")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text(viewModel.totalSpending.asCurrency())
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 4) {
                        Image(systemName: viewModel.spendingTrend >= 0 ? "arrow.up.right" : "arrow.down.right")
                        Text(abs(viewModel.spendingTrend).asPercentage())
                    }
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(viewModel.spendingTrend >= 0 ? .finDanger : .finSuccess)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        (viewModel.spendingTrend >= 0 ? Color.finDanger : Color.finSuccess).opacity(0.1)
                    )
                    .cornerRadius(6)

                    Text("vs last period")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            }

            // Mini stat row
            HStack(spacing: 16) {
                miniStat(label: "Avg/Day", value: viewModel.averageDailySpending.asCurrency())
                miniStat(label: "Transactions", value: "\(viewModel.transactionCount)")
                miniStat(label: "Largest", value: viewModel.largestTransaction.asCurrency())
            }
        }
        .padding(16)
        .cardStyle()
    }

    private func miniStat(label: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Spending Trend Chart

    private var spendingTrendChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Spending Trend")
                .font(.headline)

            // Simple bar chart
            HStack(alignment: .bottom, spacing: 4) {
                ForEach(viewModel.dailySpending.indices, id: \.self) { index in
                    let spending = viewModel.dailySpending[index]
                    let maxSpending = viewModel.dailySpending.max() ?? 1

                    VStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(
                                LinearGradient(
                                    colors: [.finPrimary, .finSecondary],
                                    startPoint: .bottom,
                                    endPoint: .top
                                )
                            )
                            .frame(
                                height: max(4, CGFloat(spending / maxSpending) * 120)
                            )

                        if index % 5 == 0 {
                            Text("\(index + 1)")
                                .font(.system(size: 8))
                                .foregroundColor(.gray)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 140)
        }
        .padding(16)
        .cardStyle()
    }

    // MARK: - Category Breakdown

    private var categoryBreakdownSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("By Category")
                .font(.headline)

            VStack(spacing: 12) {
                ForEach(viewModel.categoryData, id: \.category) { item in
                    HStack(spacing: 12) {
                        // Icon
                        ZStack {
                            Circle()
                                .fill(Color.finPrimary.opacity(0.1))
                                .frame(width: 36, height: 36)
                            Image(systemName: item.category.iconName)
                                .font(.system(size: 14))
                                .foregroundColor(.finPrimary)
                        }

                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.category.rawValue.capitalized)
                                .font(.subheadline)
                                .fontWeight(.medium)

                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 3)
                                        .fill(Color.gray.opacity(0.1))
                                    RoundedRectangle(cornerRadius: 3)
                                        .fill(LinearGradient(
                                            colors: [.finPrimary, .finSecondary],
                                            startPoint: .leading, endPoint: .trailing
                                        ))
                                        .frame(width: geo.size.width * item.percentage / 100)
                                }
                            }
                            .frame(height: 6)
                        }

                        VStack(alignment: .trailing, spacing: 2) {
                            Text(item.amount.asCurrency())
                                .font(.caption)
                                .fontWeight(.semibold)
                            Text(item.percentage.asPercentage(decimals: 0))
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
        .padding(16)
        .cardStyle()
    }

    // MARK: - Monthly Comparison

    private var monthlyComparisonCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Income vs Expenses")
                .font(.headline)

            HStack(spacing: 20) {
                VStack(spacing: 8) {
                    Circle()
                        .fill(Color.finSuccess.opacity(0.15))
                        .frame(width: 56, height: 56)
                        .overlay(
                            Image(systemName: "arrow.down.circle.fill")
                                .font(.title2)
                                .foregroundColor(.finSuccess)
                        )
                    Text("Income")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(viewModel.totalIncome.asCurrency())
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.finSuccess)
                }
                .frame(maxWidth: .infinity)

                VStack(spacing: 8) {
                    Circle()
                        .fill(Color.finDanger.opacity(0.15))
                        .frame(width: 56, height: 56)
                        .overlay(
                            Image(systemName: "arrow.up.circle.fill")
                                .font(.title2)
                                .foregroundColor(.finDanger)
                        )
                    Text("Expenses")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(viewModel.totalSpending.asCurrency())
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.finDanger)
                }
                .frame(maxWidth: .infinity)

                VStack(spacing: 8) {
                    Circle()
                        .fill(Color.finPrimary.opacity(0.15))
                        .frame(width: 56, height: 56)
                        .overlay(
                            Image(systemName: "equal.circle.fill")
                                .font(.title2)
                                .foregroundColor(.finPrimary)
                        )
                    Text("Net")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text((viewModel.totalIncome - viewModel.totalSpending).asCurrency())
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.finPrimary)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(16)
        .cardStyle()
    }

    // MARK: - Insights

    private var insightsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Insights")
                .font(.headline)

            ForEach(viewModel.insights, id: \.title) { insight in
                HStack(spacing: 12) {
                    Image(systemName: insight.icon)
                        .font(.title3)
                        .foregroundColor(insight.isPositive ? .finSuccess : .finWarning)
                        .frame(width: 32)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(insight.title)
                            .font(.subheadline)
                            .fontWeight(.medium)
                        Text(insight.description)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    (insight.isPositive ? Color.finSuccess : Color.finWarning).opacity(0.06)
                )
                .cornerRadius(12)
            }
        }
    }
}

// MARK: - Analytics Period

enum AnalyticsPeriod: String, CaseIterable {
    case week = "7d"
    case month = "30d"
    case quarter = "90d"
    case year = "365d"

    var displayName: String {
        switch self {
        case .week: return "Week"
        case .month: return "Month"
        case .quarter: return "Quarter"
        case .year: return "Year"
        }
    }
}
