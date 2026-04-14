// TransactionRowView.swift
// FinConnect - Real-Time Mobile Finance Engine
//
// Created by Yash Shevkar
// Copyright © 2026 FinConnect. All rights reserved.

import SwiftUI

/// A single transaction row displaying merchant, category, amount, and status.
struct TransactionRowView: View {
    let transaction: Transaction
    @State private var appeared = false

    var body: some View {
        HStack(spacing: 12) {
            // Category icon
            ZStack {
                Circle()
                    .fill(categoryColor.opacity(0.12))
                    .frame(width: 44, height: 44)

                Image(systemName: transaction.category.iconName)
                    .font(.system(size: 18))
                    .foregroundColor(categoryColor)
            }

            // Merchant and category info
            VStack(alignment: .leading, spacing: 3) {
                Text(transaction.merchantName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(1)

                HStack(spacing: 4) {
                    Text(transaction.category.rawValue.capitalized)
                        .font(.caption2)
                        .foregroundColor(.secondary)

                    if transaction.status == .pending {
                        Text("• Pending")
                            .font(.caption2)
                            .foregroundColor(.finWarning)
                    }
                }
            }

            Spacer()

            // Amount and time
            VStack(alignment: .trailing, spacing: 3) {
                Text(transaction.formattedAmount)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(transaction.isIncoming ? .finSuccess : .primary)

                Text(transaction.timestamp.relativeTimeString)
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
        }
        .padding(.vertical, 10)
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 10)
        .onAppear {
            withAnimation(.easeOut(duration: 0.3)) {
                appeared = true
            }
        }
    }

    private var categoryColor: Color {
        if let hex = UInt(transaction.category.colorHex.dropFirst(), radix: 16) {
            return Color(
                red: Double((hex >> 16) & 0xFF) / 255.0,
                green: Double((hex >> 8) & 0xFF) / 255.0,
                blue: Double(hex & 0xFF) / 255.0
            )
        }
        return .finPrimary
    }
}

#Preview {
    VStack {
        TransactionRowView(transaction: .sample(type: .debit, category: .groceries, amount: 45.99))
        TransactionRowView(transaction: .sample(type: .credit, category: .salary, amount: 3500.00))
        TransactionRowView(transaction: .sample(type: .debit, category: .dining, amount: 28.50))
    }
    .padding()
}
