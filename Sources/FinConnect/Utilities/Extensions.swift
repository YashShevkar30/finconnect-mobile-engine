// Extensions.swift
// FinConnect - Real-Time Mobile Finance Engine
//
// Created by Yash Shevkar
// Copyright © 2026 FinConnect. All rights reserved.

import Foundation
import SwiftUI

// MARK: - Date Extensions

extension Date {
    /// Returns a human-readable relative time string (e.g., "2 hours ago").
    var relativeTimeString: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: self, relativeTo: Date())
    }

    /// Returns formatted date string for transaction display.
    var transactionDateString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: self)
    }

    /// Returns ISO 8601 formatted string for API communication.
    var iso8601String: String {
        ISO8601DateFormatter().string(from: self)
    }
}

// MARK: - Double Extensions

extension Double {
    /// Formats as currency string with symbol.
    func asCurrency(code: String = "USD") -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = code
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 2
        return formatter.string(from: NSNumber(value: self)) ?? "$0.00"
    }

    /// Formats as percentage string.
    func asPercentage(decimals: Int = 1) -> String {
        return String(format: "%.\(decimals)f%%", self)
    }

    /// Formats as compact number (e.g., 1.2M, 345K).
    var compactFormatted: String {
        let absValue = abs(self)
        let sign = self < 0 ? "-" : ""

        switch absValue {
        case 1_000_000_000...:
            return "\(sign)\(String(format: "%.1f", absValue / 1_000_000_000))B"
        case 1_000_000...:
            return "\(sign)\(String(format: "%.1f", absValue / 1_000_000))M"
        case 1_000...:
            return "\(sign)\(String(format: "%.1f", absValue / 1_000))K"
        default:
            return "\(sign)\(String(format: "%.2f", absValue))"
        }
    }
}

// MARK: - String Extensions

extension String {
    /// Masks sensitive data, showing only the last 4 characters.
    var masked: String {
        guard count > 4 else { return String(repeating: "•", count: count) }
        return String(repeating: "•", count: count - 4) + suffix(4)
    }

    /// Validates email format.
    var isValidEmail: Bool {
        let pattern = #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
        return range(of: pattern, options: .regularExpression) != nil
    }

    /// Trims whitespace and newlines.
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

// MARK: - View Extensions

extension View {
    /// Applies a card-style modifier with shadow and rounded corners.
    func cardStyle(cornerRadius: CGFloat = 16, shadowRadius: CGFloat = 8) -> some View {
        self
            .background(Color(.systemBackground))
            .cornerRadius(cornerRadius)
            .shadow(color: .black.opacity(0.08), radius: shadowRadius, x: 0, y: 4)
    }

    /// Applies a shimmer loading effect.
    func shimmer(isActive: Bool) -> some View {
        self
            .redacted(reason: isActive ? .placeholder : [])
            .opacity(isActive ? 0.6 : 1.0)
            .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: isActive)
    }

    /// Conditional view modifier.
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}

// MARK: - Color Extensions

extension Color {
    static let finPrimary = Color(red: 0.2, green: 0.4, blue: 0.9)
    static let finSecondary = Color(red: 0.55, green: 0.35, blue: 0.95)
    static let finSuccess = Color(red: 0.2, green: 0.78, blue: 0.45)
    static let finDanger = Color(red: 0.95, green: 0.3, blue: 0.35)
    static let finWarning = Color(red: 0.98, green: 0.75, blue: 0.18)
    static let finBackground = Color(red: 0.96, green: 0.97, blue: 0.98)
}

// MARK: - Data Extensions

extension Data {
    /// Returns hex-encoded string representation.
    var hexString: String {
        map { String(format: "%02hhx", $0) }.joined()
    }

    /// Initializes Data from a hex string.
    init?(hexString: String) {
        let length = hexString.count / 2
        var data = Data(capacity: length)
        var index = hexString.startIndex
        for _ in 0..<length {
            let nextIndex = hexString.index(index, offsetBy: 2)
            guard let byte = UInt8(hexString[index..<nextIndex], radix: 16) else { return nil }
            data.append(byte)
            index = nextIndex
        }
        self = data
    }
}
