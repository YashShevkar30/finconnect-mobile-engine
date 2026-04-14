// SettingsView.swift
// FinConnect - Real-Time Mobile Finance Engine
//
// Created by Yash Shevkar
// Copyright © 2026 FinConnect. All rights reserved.

import SwiftUI

/// Application settings view with theme, notification, security, and debug options.
struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var notificationsEnabled = true
    @State private var biometricEnabled = true
    @State private var darkMode = false
    @State private var showDebugInfo = false
    @State private var showLogoutAlert = false

    var body: some View {
        NavigationStack {
            List {
                // Profile Section
                Section {
                    HStack(spacing: 16) {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [.finPrimary, .finSecondary],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 60, height: 60)
                            .overlay(
                                Text("YS")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                            )

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Yash Shevkar")
                                .font(.headline)
                            Text("yash.shevkar@finconnect.io")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }

                // Preferences
                Section("Preferences") {
                    Toggle(isOn: $notificationsEnabled) {
                        Label("Push Notifications", systemImage: "bell.fill")
                    }
                    .tint(.finPrimary)

                    Toggle(isOn: $darkMode) {
                        Label("Dark Mode", systemImage: "moon.fill")
                    }
                    .tint(.finPrimary)

                    HStack {
                        Label("Currency", systemImage: "dollarsign.circle.fill")
                        Spacer()
                        Text("USD")
                            .foregroundColor(.secondary)
                    }

                    HStack {
                        Label("Language", systemImage: "globe")
                        Spacer()
                        Text("English")
                            .foregroundColor(.secondary)
                    }
                }

                // Security
                Section("Security") {
                    Toggle(isOn: $biometricEnabled) {
                        Label("Face ID / Touch ID", systemImage: "faceid")
                    }
                    .tint(.finPrimary)

                    NavigationLink {
                        Text("Change Password")
                    } label: {
                        Label("Change Password", systemImage: "lock.fill")
                    }

                    NavigationLink {
                        Text("Two-Factor Auth")
                    } label: {
                        Label("Two-Factor Authentication", systemImage: "shield.checkered")
                    }

                    NavigationLink {
                        Text("Trusted Devices")
                    } label: {
                        Label("Trusted Devices", systemImage: "iphone.gen2")
                    }
                }

                // Support
                Section("Support") {
                    NavigationLink {
                        Text("Help Center")
                    } label: {
                        Label("Help Center", systemImage: "questionmark.circle")
                    }

                    NavigationLink {
                        Text("Privacy Policy")
                    } label: {
                        Label("Privacy Policy", systemImage: "hand.raised.fill")
                    }

                    NavigationLink {
                        Text("Terms of Service")
                    } label: {
                        Label("Terms of Service", systemImage: "doc.text")
                    }
                }

                // Debug
                Section("Developer") {
                    Button(action: { showDebugInfo.toggle() }) {
                        Label("Debug Information", systemImage: "ant.fill")
                    }

                    HStack {
                        Label("Version", systemImage: "info.circle")
                        Spacer()
                        Text("2.1.0 (Build 142)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                // Logout
                Section {
                    Button(role: .destructive, action: { showLogoutAlert = true }) {
                        HStack {
                            Spacer()
                            Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
                                .fontWeight(.semibold)
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Settings")
            .alert("Sign Out", isPresented: $showLogoutAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Sign Out", role: .destructive) {
                    Task {
                        await AuthService.shared.logout()
                        appState.isAuthenticated = false
                    }
                }
            } message: {
                Text("Are you sure you want to sign out?")
            }
            .sheet(isPresented: $showDebugInfo) {
                DebugInfoView()
            }
        }
    }
}

// MARK: - Debug Info View

struct DebugInfoView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("Network") {
                    debugRow("Base URL", "api.finconnect.io/v2")
                    debugRow("Protocol", "HTTP/2 + TLS 1.3")
                    debugRow("Max Connections", "8 per host")
                    debugRow("Timeout", "30s")
                }

                Section("Encryption") {
                    debugRow("Algorithm", "AES-256-GCM")
                    debugRow("Key Rotation", "24h interval")
                    debugRow("Hashing", "SHA-256 + HMAC")
                }

                Section("Sync") {
                    debugRow("Active Tier", "ACTIVE")
                    debugRow("Interval", "30s")
                    debugRow("Coalescing", "Enabled")
                }

                Section("Battery") {
                    debugRow("Power State", "NORMAL")
                    debugRow("Estimated Savings", "22.8%")
                    debugRow("Animations", "Enabled")
                }

                Section("Cache") {
                    debugRow("Entries", "42")
                    debugRow("Hit Rate", "85%")
                    debugRow("TTL", "300s")
                }
            }
            .navigationTitle("Debug Info")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func debugRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
            Spacer()
            Text(value)
                .font(.caption)
                .foregroundColor(.secondary)
                .monospaced()
        }
    }
}
