// User.swift
// FinConnect - Real-Time Mobile Finance Engine
//
// Created by Yash Shevkar
// Copyright © 2026 FinConnect. All rights reserved.

import Foundation

/// Represents an authenticated user within the FinConnect platform.
public struct User: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let email: String
    public let firstName: String
    public let lastName: String
    public let phone: String?
    public let avatarURL: String?
    public let preferences: UserPreferences
    public let security: SecuritySettings
    public let accountIds: [String]
    public let createdAt: Date
    public let lastLoginAt: Date

    // MARK: - Computed Properties

    public var fullName: String {
        "\(firstName) \(lastName)"
    }

    public var initials: String {
        let firstInitial = firstName.prefix(1).uppercased()
        let lastInitial = lastName.prefix(1).uppercased()
        return "\(firstInitial)\(lastInitial)"
    }

    // MARK: - User Preferences

    public struct UserPreferences: Codable, Hashable, Sendable {
        public let defaultCurrency: Transaction.CurrencyCode
        public let language: String
        public let timezone: String
        public let notificationsEnabled: Bool
        public let biometricAuthEnabled: Bool
        public let darkModePreference: DarkModePreference
        public let transactionAlertThreshold: Double?

        public enum DarkModePreference: String, Codable, Sendable {
            case system = "SYSTEM"
            case light = "LIGHT"
            case dark = "DARK"
        }
    }

    // MARK: - Security Settings

    public struct SecuritySettings: Codable, Hashable, Sendable {
        public let twoFactorEnabled: Bool
        public let twoFactorMethod: TwoFactorMethod?
        public let trustedDevices: [TrustedDevice]
        public let lastPasswordChange: Date
        public let sessionTimeoutMinutes: Int

        public enum TwoFactorMethod: String, Codable, Sendable {
            case sms = "SMS"
            case authenticator = "AUTHENTICATOR"
            case biometric = "BIOMETRIC"
        }

        public struct TrustedDevice: Codable, Hashable, Sendable {
            public let id: String
            public let name: String
            public let platform: String
            public let lastUsed: Date
        }
    }
}

// MARK: - User Extensions

extension User {
    /// Creates a sample user for previews and testing.
    static var sample: User {
        User(
            id: "USR-001",
            email: "yash.shevkar@finconnect.io",
            firstName: "Yash",
            lastName: "Shevkar",
            phone: "+1-555-0123",
            avatarURL: nil,
            preferences: UserPreferences(
                defaultCurrency: .usd,
                language: "en-US",
                timezone: "America/Los_Angeles",
                notificationsEnabled: true,
                biometricAuthEnabled: true,
                darkModePreference: .system,
                transactionAlertThreshold: 500.0
            ),
            security: SecuritySettings(
                twoFactorEnabled: true,
                twoFactorMethod: .biometric,
                trustedDevices: [
                    SecuritySettings.TrustedDevice(
                        id: "DEV-001",
                        name: "iPhone 15 Pro",
                        platform: "iOS 17",
                        lastUsed: Date()
                    )
                ],
                lastPasswordChange: Date().addingTimeInterval(-86400 * 30),
                sessionTimeoutMinutes: 30
            ),
            accountIds: ["ACC-001", "ACC-002", "ACC-003"],
            createdAt: Date().addingTimeInterval(-86400 * 365),
            lastLoginAt: Date()
        )
    }
}
