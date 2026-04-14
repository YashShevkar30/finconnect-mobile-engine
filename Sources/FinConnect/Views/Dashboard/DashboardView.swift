// DashboardView.swift
// FinConnect - Real-Time Mobile Finance Engine
//
// Created by Yash Shevkar
// Copyright © 2026 FinConnect. All rights reserved.

import SwiftUI

/// Main dashboard view displaying account overview, recent transactions, and quick actions.
struct DashboardView: View {
    @StateObject private var viewModel = DashboardViewModel()
    @EnvironmentObject var appState: AppState
    @State private var showNotifications = false

    var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {
                    // Greeting Header
                    greetingHeader

                    // Balance Cards Carousel
                    balanceCardsSection

                    // Quick Actions
                    quickActionsGrid

                    // Spending Overview
                    spendingOverviewCard

                    // Recent Transactions
                    recentTransactionsSection

                    // Cash Flow Indicator
                    cashFlowCard
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            .background(Color.finBackground.ignoresSafeArea())
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showNotifications.toggle() }) {
                        Image(systemName: "bell.badge.fill")
                            .foregroundColor(.finPrimary)
                    }
                }
            }
            .refreshable {
                await viewModel.refreshData()
            }
            .task {
                await viewModel.loadDashboard()
            }
        }
    }

    // MARK: - Greeting Header

    private var greetingHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.greetingMessage)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Text(viewModel.userName)
                    .font(.title2)
                    .fontWeight(.bold)
            }

            Spacer()

            // Profile avatar
            Circle()
                .fill(
                    LinearGradient(
                        colors: [.finPrimary, .finSecondary],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 48, height: 48)
                .overlay(
                    Text(viewModel.userInitials)
                        .font(.headline)
                        .foregroundColor(.white)
                )
        }
        .padding(.top, 8)
    }

    // MARK: - Balance Cards

    private var balanceCardsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Accounts")
                .font(.headline)
                .foregroundColor(.primary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.accounts) { account in
                        BalanceCardView(account: account)
                            .frame(width: 280)
                    }
                }
                .padding(.horizontal, 2)
            }
        }
    }

    // MARK: - Quick Actions

    private var quickActionsGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions")
                .font(.headline)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 4), spacing: 12) {
                QuickActionButton(icon: "arrow.up.right", label: "Send", color: .finPrimary)
                QuickActionButton(icon: "arrow.down.left", label: "Request", color: .finSuccess)
                QuickActionButton(icon: "creditcard", label: "Pay Bills", color: .finSecondary)
                QuickActionButton(icon: "chart.bar", label: "Invest", color: .finWarning)
            }
        }
        .cardStyle()
        .padding(.vertical, 4)
    }

    // MARK: - Spending Overview

    private var spendingOverviewCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Spending This Month")
                    .font(.headline)
                Spacer()
                Text(viewModel.monthlySpending.asCurrency())
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(.finDanger)
            }

            // Category breakdown bars
            VStack(spacing: 8) {
                ForEach(viewModel.topCategories, id: \.category) { item in
                    HStack(spacing: 12) {
                        Image(systemName: item.category.iconName)
                            .frame(width: 24)
                            .foregroundColor(.finPrimary)

                        Text(item.category.rawValue.capitalized)
                            .font(.caption)
                            .frame(width: 80, alignment: .leading)

                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.gray.opacity(0.15))

                                RoundedRectangle(cornerRadius: 4)
                                    .fill(
                                        LinearGradient(
                                            colors: [.finPrimary, .finSecondary],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(width: geo.size.width * item.percentage / 100)
                            }
                        }
                        .frame(height: 8)

                        Text(item.amount.asCurrency())
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .frame(width: 60, alignment: .trailing)
                    }
                }
            }
        }
        .padding(16)
        .cardStyle()
    }

    // MARK: - Recent Transactions

    private var recentTransactionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Transactions")
                    .font(.headline)
                Spacer()
                NavigationLink("See All") {
                    TransactionListView()
                }
                .font(.subheadline)
                .foregroundColor(.finPrimary)
            }

            VStack(spacing: 2) {
                ForEach(viewModel.recentTransactions.prefix(5)) { transaction in
                    TransactionRowView(transaction: transaction)
                }
            }
        }
        .padding(16)
        .cardStyle()
    }

    // MARK: - Cash Flow Card

    private var cashFlowCard: some View {
        HStack(spacing: 24) {
            cashFlowItem(
                title: "Income",
                amount: viewModel.monthlyIncome,
                icon: "arrow.down.circle.fill",
                color: .finSuccess
            )
            Divider()
            cashFlowItem(
                title: "Expenses",
                amount: viewModel.monthlyExpense,
                icon: "arrow.up.circle.fill",
                color: .finDanger
            )
        }
        .padding(20)
        .cardStyle()
    }

    private func cashFlowItem(title: String, amount: Double, icon: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(amount.asCurrency())
                .font(.headline)
                .fontWeight(.semibold)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Quick Action Button

struct QuickActionButton: View {
    let icon: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Circle()
                .fill(color.opacity(0.12))
                .frame(width: 52, height: 52)
                .overlay(
                    Image(systemName: icon)
                        .foregroundColor(color)
                        .font(.system(size: 20))
                )

            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
}
