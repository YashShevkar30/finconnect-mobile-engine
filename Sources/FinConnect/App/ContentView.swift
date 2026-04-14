// ContentView.swift
// FinConnect - Real-Time Mobile Finance Engine
//
// Created by Yash Shevkar
// Copyright © 2026 FinConnect. All rights reserved.

import SwiftUI

/// Root content view managing tab-based navigation.
struct ContentView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        Group {
            if appState.isLoading {
                SplashView()
            } else if appState.isAuthenticated {
                MainTabView()
            } else {
                AuthenticationView()
            }
        }
        .animation(.easeInOut(duration: 0.3), value: appState.isLoading)
        .animation(.easeInOut(duration: 0.3), value: appState.isAuthenticated)
    }
}

// MARK: - Main Tab View

/// Primary tab-based navigation interface.
struct MainTabView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        TabView(selection: $appState.selectedTab) {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "chart.bar.fill")
                }
                .tag(AppState.AppTab.dashboard)

            TransactionListView()
                .tabItem {
                    Label("Transactions", systemImage: "list.bullet.rectangle")
                }
                .tag(AppState.AppTab.transactions)

            AnalyticsView()
                .tabItem {
                    Label("Analytics", systemImage: "chart.xyaxis.line")
                }
                .tag(AppState.AppTab.analytics)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(AppState.AppTab.settings)
        }
        .tint(.accentColor)
    }
}

// MARK: - Splash View

/// Initial loading splash screen.
struct SplashView: View {
    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0.5

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "banknote.fill")
                .font(.system(size: 72))
                .foregroundStyle(.linearGradient(
                    colors: [.blue, .purple],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .scaleEffect(scale)
                .opacity(opacity)

            Text("FinConnect")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(.primary)

            ProgressView()
                .progressViewStyle(.circular)
                .tint(.blue)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2).repeatForever()) {
                scale = 1.0
                opacity = 1.0
            }
        }
    }
}

// MARK: - Authentication View (Placeholder)

/// Authentication gate view.
struct AuthenticationView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        VStack(spacing: 32) {
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 64))
                .foregroundColor(.blue)

            Text("Welcome to FinConnect")
                .font(.title)
                .fontWeight(.bold)

            Text("Secure Financial Management")
                .font(.subheadline)
                .foregroundColor(.secondary)

            Button(action: {
                withAnimation {
                    appState.isAuthenticated = true
                }
            }) {
                Text("Sign In")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(12)
            }
            .padding(.horizontal, 40)
        }
    }
}
