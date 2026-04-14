// BalanceCardView.swift
// FinConnect - Real-Time Mobile Finance Engine
//
// Created by Yash Shevkar
// Copyright © 2026 FinConnect. All rights reserved.

import SwiftUI

/// Displays an account balance card with gradient styling and account details.
/// Designed to be used in a horizontal scroll carousel on the dashboard.
struct BalanceCardView: View {
    let account: Account
    @State private var isBalanceHidden: Bool = false
    @State private var animatedBalance: Double = 0

    /// Gradient presets based on account type.
    private var cardGradient: LinearGradient {
        switch account.type {
        case .checking:
            return LinearGradient(
                colors: [
                    Color(red: 0.15, green: 0.35, blue: 0.85),
                    Color(red: 0.35, green: 0.20, blue: 0.90)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .savings:
            return LinearGradient(
                colors: [
                    Color(red: 0.10, green: 0.65, blue: 0.55),
                    Color(red: 0.15, green: 0.50, blue: 0.78)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .creditCard:
            return LinearGradient(
                colors: [
                    Color(red: 0.75, green: 0.20, blue: 0.40),
                    Color(red: 0.90, green: 0.30, blue: 0.25)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .investment:
            return LinearGradient(
                colors: [
                    Color(red: 0.85, green: 0.55, blue: 0.10),
                    Color(red: 0.90, green: 0.35, blue: 0.20)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        default:
            return LinearGradient(
                colors: [
                    Color(red: 0.30, green: 0.30, blue: 0.35),
                    Color(red: 0.15, green: 0.15, blue: 0.20)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Top section: Account type and hide toggle
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: account.type.iconName)
                        .font(.system(size: 16))
                    Text(account.type.displayName)
                        .font(.subheadline)
                        .fontWeight(.medium)
                }

                Spacer()

                Button(action: { withAnimation(.easeInOut) { isBalanceHidden.toggle() } }) {
                    Image(systemName: isBalanceHidden ? "eye.slash.fill" : "eye.fill")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))
                }
            }
            .foregroundColor(.white.opacity(0.85))

            Spacer().frame(height: 20)

            // Account name
            Text(account.name)
                .font(.caption)
                .foregroundColor(.white.opacity(0.6))

            Spacer().frame(height: 4)

            // Balance
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                if isBalanceHidden {
                    Text("••••••")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                } else {
                    Text(account.balance.formattedAvailable)
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .contentTransition(.numericText())
                }
            }

            Spacer().frame(height: 16)

            // Bottom: Account number and last updated
            HStack {
                Text(account.maskedAccountNumber)
                    .font(.caption2)
                    .tracking(2)

                Spacer()

                Text("Updated \(account.balance.lastUpdated.relativeTimeString)")
                    .font(.caption2)
            }
            .foregroundColor(.white.opacity(0.5))

            Spacer().frame(height: 8)

            // Pending indicator
            if account.balance.pending > 0 {
                HStack(spacing: 4) {
                    Circle()
                        .fill(Color.yellow)
                        .frame(width: 6, height: 6)
                    Text("\(account.balance.pending.asCurrency()) pending")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.7))
                }
            }
        }
        .padding(20)
        .background(
            ZStack {
                cardGradient

                // Decorative circles
                Circle()
                    .fill(Color.white.opacity(0.05))
                    .frame(width: 150, height: 150)
                    .offset(x: 80, y: -40)

                Circle()
                    .fill(Color.white.opacity(0.03))
                    .frame(width: 100, height: 100)
                    .offset(x: -60, y: 60)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.2), radius: 15, x: 0, y: 8)
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 16) {
        BalanceCardView(account: .sample(type: .checking))
        BalanceCardView(account: .sample(type: .savings))
        BalanceCardView(account: .sample(type: .creditCard))
    }
    .padding()
    .background(Color.finBackground)
}
