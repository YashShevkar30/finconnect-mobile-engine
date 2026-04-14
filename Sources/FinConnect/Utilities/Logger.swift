// Logger.swift
// FinConnect - Real-Time Mobile Finance Engine
//
// Created by Yash Shevkar
// Copyright © 2026 FinConnect. All rights reserved.

import Foundation
import os.log

/// Thread-safe logging utility with structured log levels and subsystem categorization.
/// Provides consistent debug output across the entire application with minimal overhead.
public final class Logger: Sendable {
    public static let shared = Logger()

    private let osLog: OSLog
    private let subsystem: String

    public enum Level: String, Sendable {
        case debug = "DEBUG"
        case info = "INFO"
        case warning = "WARNING"
        case error = "ERROR"
        case critical = "CRITICAL"
    }

    private init(subsystem: String = "com.finconnect.app") {
        self.subsystem = subsystem
        self.osLog = OSLog(subsystem: subsystem, category: "FinConnect")
    }

    // MARK: - Public API

    /// Logs a debug-level message. Stripped in release builds.
    public func debug(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        #if DEBUG
        log(level: .debug, message: message, file: file, function: function, line: line)
        #endif
    }

    /// Logs an info-level message.
    public func info(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        log(level: .info, message: message, file: file, function: function, line: line)
    }

    /// Logs a warning-level message.
    public func warning(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        log(level: .warning, message: message, file: file, function: function, line: line)
    }

    /// Logs an error-level message with optional error context.
    public func error(_ message: String, error: Error? = nil, file: String = #file, function: String = #function, line: Int = #line) {
        var fullMessage = message
        if let error = error {
            fullMessage += " | Error: \(error.localizedDescription)"
        }
        log(level: .error, message: fullMessage, file: file, function: function, line: line)
    }

    /// Logs a critical-level message for fatal issues.
    public func critical(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        log(level: .critical, message: message, file: file, function: function, line: line)
    }

    // MARK: - Performance Logging

    /// Measures and logs execution time of a closure.
    public func measureExecutionTime<T>(_ label: String, operation: () async throws -> T) async rethrows -> T {
        let startTime = CFAbsoluteTimeGetCurrent()
        let result = try await operation()
        let elapsed = CFAbsoluteTimeGetCurrent() - startTime
        info("\(label) completed in \(String(format: "%.4f", elapsed))s")
        return result
    }

    // MARK: - Private

    private func log(level: Level, message: String, file: String, function: String, line: Int) {
        let fileName = URL(fileURLWithPath: file).lastPathComponent
        let timestamp = ISO8601DateFormatter().string(from: Date())
        let logEntry = "[\(timestamp)] [\(level.rawValue)] [\(fileName):\(line)] \(function) → \(message)"

        let osLogType: OSLogType
        switch level {
        case .debug: osLogType = .debug
        case .info: osLogType = .info
        case .warning: osLogType = .default
        case .error: osLogType = .error
        case .critical: osLogType = .fault
        }

        os_log("%{public}@", log: osLog, type: osLogType, logEntry)

        #if DEBUG
        print(logEntry)
        #endif
    }
}
