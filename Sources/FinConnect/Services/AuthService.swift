// AuthService.swift
// FinConnect - Real-Time Mobile Finance Engine
//
// Created by Yash Shevkar
// Copyright © 2026 FinConnect. All rights reserved.

import Foundation
import Security

/// Manages authentication state, JWT token lifecycle, and secure credential storage.
/// Uses iOS Keychain for persistent, encrypted storage of sensitive authentication data.
public actor AuthService {
    public static let shared = AuthService()

    // MARK: - Properties

    private var currentUser: User?
    private var accessToken: String?
    private var refreshToken: String?
    private var tokenExpirationDate: Date?

    private let keychainService = "com.finconnect.auth"
    private let accessTokenKey = "access_token"
    private let refreshTokenKey = "refresh_token"

    // MARK: - Authentication

    /// Authenticates user with email and password credentials.
    public func login(email: String, password: String) async throws -> User {
        Logger.shared.info("Initiating login for: \(email.masked)")

        let response: AuthResponse = try await NetworkManager.shared.request(
            .login(email: email, password: password),
            responseType: AuthResponse.self
        )

        // Store tokens securely
        accessToken = response.accessToken
        refreshToken = response.refreshToken
        tokenExpirationDate = Date().addingTimeInterval(TimeInterval(response.expiresIn))

        // Persist to Keychain
        try saveToKeychain(key: accessTokenKey, value: response.accessToken)
        try saveToKeychain(key: refreshTokenKey, value: response.refreshToken)

        // Configure network manager with new token
        await NetworkManager.shared.setAuthToken(
            response.accessToken,
            refreshToken: response.refreshToken
        )

        currentUser = response.user
        Logger.shared.info("Login successful for user: \(response.user.id)")

        return response.user
    }

    /// Registers a new user account.
    public func register(
        email: String,
        password: String,
        firstName: String,
        lastName: String
    ) async throws -> User {
        Logger.shared.info("Registering new user: \(email.masked)")

        let response: AuthResponse = try await NetworkManager.shared.request(
            .register(email: email, password: password, firstName: firstName, lastName: lastName),
            responseType: AuthResponse.self
        )

        accessToken = response.accessToken
        refreshToken = response.refreshToken
        tokenExpirationDate = Date().addingTimeInterval(TimeInterval(response.expiresIn))

        try saveToKeychain(key: accessTokenKey, value: response.accessToken)
        try saveToKeychain(key: refreshTokenKey, value: response.refreshToken)

        await NetworkManager.shared.setAuthToken(
            response.accessToken,
            refreshToken: response.refreshToken
        )

        currentUser = response.user
        Logger.shared.info("Registration successful for user: \(response.user.id)")

        return response.user
    }

    /// Logs out the current user and clears all authentication state.
    public func logout() async {
        Logger.shared.info("Logging out user: \(currentUser?.id ?? "unknown")")

        // Attempt server-side logout
        do {
            let _: EmptyResponse = try await NetworkManager.shared.request(
                .logout,
                responseType: EmptyResponse.self
            )
        } catch {
            Logger.shared.warning("Server logout failed: \(error.localizedDescription)")
        }

        // Clear local state
        currentUser = nil
        accessToken = nil
        refreshToken = nil
        tokenExpirationDate = nil

        // Clear keychain
        deleteFromKeychain(key: accessTokenKey)
        deleteFromKeychain(key: refreshTokenKey)

        // Clear network auth
        await NetworkManager.shared.clearAuth()

        Logger.shared.info("Logout completed")
    }

    /// Restores authentication state from Keychain on app launch.
    public func restoreSession() async -> Bool {
        Logger.shared.info("Attempting session restoration...")

        guard let storedToken = loadFromKeychain(key: accessTokenKey),
              let storedRefresh = loadFromKeychain(key: refreshTokenKey) else {
            Logger.shared.info("No stored session found")
            return false
        }

        accessToken = storedToken
        refreshToken = storedRefresh

        await NetworkManager.shared.setAuthToken(storedToken, refreshToken: storedRefresh)

        // Validate token by fetching user profile
        do {
            let response: APIResponse<User> = try await NetworkManager.shared.request(
                .getUserProfile,
                responseType: APIResponse<User>.self
            )
            currentUser = response.data
            Logger.shared.info("Session restored for user: \(response.data.id)")
            return true
        } catch {
            Logger.shared.warning("Session restoration failed: \(error.localizedDescription)")
            await logout()
            return false
        }
    }

    /// Returns the currently authenticated user.
    public func getCurrentUser() -> User? {
        return currentUser
    }

    /// Checks if the user is currently authenticated.
    public var isAuthenticated: Bool {
        return accessToken != nil && currentUser != nil
    }

    /// Checks if the access token is expired.
    public var isTokenExpired: Bool {
        guard let expiration = tokenExpirationDate else { return true }
        return Date() >= expiration
    }

    // MARK: - Keychain Operations

    private func saveToKeychain(key: String, value: String) throws {
        let data = Data(value.utf8)

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: key,
        ]

        // Delete existing item
        SecItemDelete(query as CFDictionary)

        // Add new item
        var addQuery = query
        addQuery[kSecValueData as String] = data
        addQuery[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly

        let status = SecItemAdd(addQuery as CFDictionary, nil)
        guard status == errSecSuccess else {
            Logger.shared.error("Keychain save failed with status: \(status)")
            throw AuthError.keychainError(status: status)
        }
    }

    private func loadFromKeychain(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess, let data = result as? Data else {
            return nil
        }

        return String(data: data, encoding: .utf8)
    }

    private func deleteFromKeychain(key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: key,
        ]
        SecItemDelete(query as CFDictionary)
    }
}

// MARK: - Auth Types

struct AuthResponse: Decodable {
    let accessToken: String
    let refreshToken: String
    let expiresIn: Int
    let user: User
}

struct EmptyResponse: Decodable {}

// MARK: - Auth Errors

public enum AuthError: LocalizedError {
    case invalidCredentials
    case accountLocked
    case sessionExpired
    case keychainError(status: OSStatus)
    case biometricFailed

    public var errorDescription: String? {
        switch self {
        case .invalidCredentials: return "Invalid email or password"
        case .accountLocked: return "Account has been locked due to multiple failed attempts"
        case .sessionExpired: return "Your session has expired. Please sign in again."
        case .keychainError(let status): return "Secure storage error (code: \(status))"
        case .biometricFailed: return "Biometric authentication failed"
        }
    }
}
