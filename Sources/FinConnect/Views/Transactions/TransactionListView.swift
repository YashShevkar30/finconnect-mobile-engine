// TransactionListView.swift
// FinConnect - Real-Time Mobile Finance Engine
//
// Created by Yash Shevkar
// Copyright © 2026 FinConnect. All rights reserved.

import SwiftUI

/// Displays paginated transaction history with search, filtering, and real-time updates.
struct TransactionListView: View {
    @StateObject private var viewModel = TransactionViewModel()
    @State private var searchText = ""
    @State private var selectedFilter: TransactionFilterOption = .all
    @State private var showFilterSheet = false
    @State private var selectedTransaction: Transaction?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Filter chips
                filterChipsBar

                // Transaction list
                if viewModel.isLoading && viewModel.transactions.isEmpty {
                    loadingView
                } else if viewModel.filteredTransactions.isEmpty {
                    emptyStateView
                } else {
                    transactionList
                }
            }
            .background(Color.finBackground.ignoresSafeArea())
            .navigationTitle("Transactions")
            .searchable(text: $searchText, prompt: "Search transactions...")
            .onChange(of: searchText) { _, newValue in
                viewModel.searchQuery = newValue
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showFilterSheet.toggle() }) {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                            .foregroundColor(.finPrimary)
                    }
                }
            }
            .sheet(item: $selectedTransaction) { transaction in
                TransactionDetailView(transaction: transaction)
            }
            .sheet(isPresented: $showFilterSheet) {
                filterSheet
            }
            .task {
                await viewModel.loadTransactions()
            }
        }
    }

    // MARK: - Filter Chips

    private var filterChipsBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(TransactionFilterOption.allCases, id: \.self) { filter in
                    FilterChip(
                        title: filter.displayName,
                        isSelected: selectedFilter == filter,
                        action: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedFilter = filter
                                viewModel.selectedFilter = filter
                            }
                        }
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
        .background(Color(.systemBackground))
    }

    // MARK: - Transaction List

    private var transactionList: some View {
        ScrollView {
            LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
                ForEach(viewModel.groupedTransactions, id: \.date) { group in
                    Section {
                        ForEach(group.transactions) { transaction in
                            TransactionRowView(transaction: transaction)
                                .onTapGesture {
                                    selectedTransaction = transaction
                                }
                                .padding(.horizontal, 16)
                        }
                    } header: {
                        sectionHeader(date: group.date, total: group.total)
                    }
                }

                // Load more indicator
                if viewModel.hasMorePages {
                    ProgressView()
                        .padding()
                        .task {
                            await viewModel.loadNextPage()
                        }
                }
            }
        }
        .refreshable {
            await viewModel.refreshTransactions()
        }
    }

    private func sectionHeader(date: String, total: Double) -> some View {
        HStack {
            Text(date)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
            Spacer()
            Text(total.asCurrency())
                .font(.caption)
                .foregroundColor(total >= 0 ? .finSuccess : .finDanger)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.finBackground.opacity(0.95))
    }

    // MARK: - Loading & Empty

    private var loadingView: some View {
        VStack(spacing: 16) {
            ForEach(0..<6, id: \.self) { _ in
                HStack(spacing: 12) {
                    Circle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 44, height: 44)
                    VStack(alignment: .leading, spacing: 4) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.2))
                            .frame(width: 120, height: 14)
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.15))
                            .frame(width: 80, height: 10)
                    }
                    Spacer()
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 60, height: 14)
                }
                .padding(.horizontal, 16)
                .shimmer(isActive: true)
            }
        }
        .padding(.top, 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 56))
                .foregroundColor(.gray.opacity(0.4))
            Text("No transactions found")
                .font(.headline)
                .foregroundColor(.secondary)
            Text("Try adjusting your search or filters")
                .font(.subheadline)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.top, 60)
    }

    // MARK: - Filter Sheet

    private var filterSheet: some View {
        NavigationStack {
            List {
                Section("Transaction Type") {
                    ForEach(Transaction.TransactionType.allCases, id: \.self) { type in
                        HStack {
                            Text(type.rawValue.capitalized)
                            Spacer()
                            if viewModel.activeTypeFilters.contains(type) {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.finPrimary)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            viewModel.toggleTypeFilter(type)
                        }
                    }
                }

                Section("Category") {
                    ForEach(Transaction.TransactionCategory.allCases, id: \.self) { category in
                        HStack {
                            Image(systemName: category.iconName)
                                .frame(width: 24)
                                .foregroundColor(.finPrimary)
                            Text(category.rawValue.capitalized)
                            Spacer()
                            if viewModel.activeCategoryFilters.contains(category) {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.finPrimary)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            viewModel.toggleCategoryFilter(category)
                        }
                    }
                }

                Section("Amount Range") {
                    HStack {
                        Text("Min:")
                        TextField("$0", value: $viewModel.minAmountFilter, format: .currency(code: "USD"))
                            .textFieldStyle(.roundedBorder)
                            .keyboardType(.decimalPad)
                    }
                    HStack {
                        Text("Max:")
                        TextField("No limit", value: $viewModel.maxAmountFilter, format: .currency(code: "USD"))
                            .textFieldStyle(.roundedBorder)
                            .keyboardType(.decimalPad)
                    }
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Reset") { viewModel.resetFilters() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Apply") { showFilterSheet = false }
                        .fontWeight(.semibold)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

// MARK: - Filter Chip

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.finPrimary : Color.gray.opacity(0.1))
                )
        }
    }
}

// MARK: - Filter Option

enum TransactionFilterOption: CaseIterable {
    case all, income, expenses, pending

    var displayName: String {
        switch self {
        case .all: return "All"
        case .income: return "Income"
        case .expenses: return "Expenses"
        case .pending: return "Pending"
        }
    }
}
