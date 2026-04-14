// TransactionDetailView.swift
// FinConnect - Real-Time Mobile Finance Engine
//
// Created by Yash Shevkar
// Copyright © 2026 FinConnect. All rights reserved.

import SwiftUI

/// Detailed view for a single transaction with full metadata display.
struct TransactionDetailView: View {
    let transaction: Transaction
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header with amount
                    amountHeader

                    // Status badge
                    statusBadge

                    // Details sections
                    detailsSection

                    // Metadata section
                    if transaction.metadata != nil {
                        metadataSection
                    }

                    // Actions
                    actionsSection
                }
                .padding(16)
            }
            .background(Color.finBackground.ignoresSafeArea())
            .navigationTitle("Transaction Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    // MARK: - Amount Header

    private var amountHeader: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: transaction.isIncoming
                                ? [.finSuccess, .finSuccess.opacity(0.7)]
                                : [.finPrimary, .finSecondary],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 72, height: 72)

                Image(systemName: transaction.category.iconName)
                    .font(.system(size: 28))
                    .foregroundColor(.white)
            }

            Text(transaction.formattedAmount)
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(transaction.isIncoming ? .finSuccess : .primary)

            Text(transaction.merchantName)
                .font(.headline)
                .foregroundColor(.secondary)

            Text(transaction.timestamp.transactionDateString)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .padding(.vertical, 12)
    }

    // MARK: - Status Badge

    private var statusBadge: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(statusColor)
                .frame(width: 8, height: 8)
            Text(transaction.status.rawValue.capitalized)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(statusColor)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(statusColor.opacity(0.1))
        .clipShape(Capsule())
    }

    private var statusColor: Color {
        switch transaction.status {
        case .completed: return .finSuccess
        case .pending: return .finWarning
        case .failed, .cancelled, .reversed: return .finDanger
        }
    }

    // MARK: - Details Section

    private var detailsSection: some View {
        VStack(spacing: 0) {
            detailRow(label: "Type", value: transaction.type.rawValue.capitalized)
            Divider().padding(.leading, 16)
            detailRow(label: "Category", value: transaction.category.rawValue.capitalized)
            Divider().padding(.leading, 16)
            detailRow(label: "Reference", value: transaction.reference)
            Divider().padding(.leading, 16)
            detailRow(label: "Account", value: transaction.accountId)
            Divider().padding(.leading, 16)
            detailRow(label: "Currency", value: transaction.currency.rawValue)

            if let settledAt = transaction.settledAt {
                Divider().padding(.leading, 16)
                detailRow(label: "Settled", value: settledAt.transactionDateString)
            }
        }
        .cardStyle()
    }

    private func detailRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    // MARK: - Metadata Section

    private var metadataSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Additional Details")
                .font(.headline)
                .padding(.horizontal, 16)

            VStack(spacing: 0) {
                if let location = transaction.metadata?.location {
                    detailRow(label: "City", value: location.city ?? "Unknown")
                    Divider().padding(.leading, 16)
                    detailRow(label: "Country", value: location.country ?? "Unknown")
                }
                if let device = transaction.metadata?.device {
                    Divider().padding(.leading, 16)
                    detailRow(label: "Device", value: device)
                }
                if let channel = transaction.metadata?.channel {
                    Divider().padding(.leading, 16)
                    detailRow(label: "Channel", value: channel)
                }
            }
            .cardStyle()
        }
    }

    // MARK: - Actions

    private var actionsSection: some View {
        VStack(spacing: 12) {
            Button(action: {}) {
                Label("Report Issue", systemImage: "exclamationmark.triangle")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.finDanger.opacity(0.1))
                    .foregroundColor(.finDanger)
                    .cornerRadius(12)
            }

            Button(action: {}) {
                Label("Share Receipt", systemImage: "square.and.arrow.up")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.finPrimary.opacity(0.1))
                    .foregroundColor(.finPrimary)
                    .cornerRadius(12)
            }
        }
    }
}

#Preview {
    TransactionDetailView(transaction: .sample())
}
