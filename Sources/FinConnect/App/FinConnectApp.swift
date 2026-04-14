// FinConnectApp.swift
// FinConnect - Real-Time Mobile Finance Engine
//
// Created by Yash Shevkar
// Copyright © 2026 FinConnect. All rights reserved.

import SwiftUI

/// Main entry point for the FinConnect application.
/// Handles app lifecycle, dependency injection, and root view configuration.
@main
struct FinConnectApp: App {
    @StateObject private var appState = AppState()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .onAppear {
                    configureAppearance()
                    initializeServices()
                }
        }
        .onChange(of: scenePhase) { _, newPhase in
            handleScenePhaseChange(newPhase)
        }
    }

    // MARK: - Configuration

    /// Configures global UI appearance settings for the application.
    private func configureAppearance() {
        let navBarAppearance = UINavigationBarAppearance()
        navBarAppearance.configureWithOpaqueBackground()
        navBarAppearance.backgroundColor = UIColor.systemBackground
        navBarAppearance.titleTextAttributes = [
            .foregroundColor: UIColor.label,
            .font: UIFont.systemFont(ofSize: 18, weight: .semibold)
        ]
        UINavigationBar.appearance().standardAppearance = navBarAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navBarAppearance
    }

    /// Initializes core services on app launch.
    private func initializeServices() {
        Task {
            await ServiceContainer.shared.initialize()
            Logger.shared.info("FinConnect services initialized successfully")
        }
    }

    /// Handles scene phase transitions for background sync optimization.
    private func handleScenePhaseChange(_ phase: ScenePhase) {
        switch phase {
        case .active:
            Logger.shared.info("App entered foreground – resuming sync")
            Task { await SyncService.shared.resumeSync() }
        case .inactive:
            Logger.shared.info("App becoming inactive")
        case .background:
            Logger.shared.info("App entered background – scheduling deferred sync")
            Task { await SyncService.shared.scheduleDeferredSync() }
        @unknown default:
            Logger.shared.warning("Unknown scene phase encountered")
        }
    }
}

// MARK: - App State

/// Observable application state managing global UI state.
@MainActor
final class AppState: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var isLoading: Bool = true
    @Published var selectedTab: AppTab = .dashboard
    @Published var networkStatus: NetworkStatus = .connected

    enum AppTab: Int, CaseIterable {
        case dashboard = 0
        case transactions
        case analytics
        case settings
    }

    enum NetworkStatus {
        case connected
        case disconnected
        case degraded
    }
}

// MARK: - Service Container

/// Centralized dependency injection container for all application services.
actor ServiceContainer {
    static let shared = ServiceContainer()

    private(set) var isInitialized = false

    func initialize() async {
        guard !isInitialized else { return }

        // Initialize core services in dependency order
        await CacheManager.shared.warmUp()
        await NetworkManager.shared.configure()

        isInitialized = true
    }
}
