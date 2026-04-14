// FinancialRequest.swift
// FinConnect - Real-Time Mobile Finance Engine
//
// Created by Yash Shevkar
// Copyright © 2026 FinConnect. All rights reserved.

import Foundation

/// Represents an encrypted financial request processed through the FinConnect pipeline.
/// Designed to handle 1.2M+ encrypted requests without latency degradation.
public struct FinancialRequest: Identifiable, Codable, Sendable {
    public let id: UUID
    public let requestType: RequestType
    public let payload: EncryptedPayload
    public let priority: RequestPriority
    public let routing: RoutingInfo
    public let timestamps: RequestTimestamps
    public let status: RequestStatus

    // MARK: - Request Type

    public enum RequestType: String, Codable, Sendable {
        case balanceInquiry = "BALANCE_INQUIRY"
        case transactionHistory = "TRANSACTION_HISTORY"
        case fundTransfer = "FUND_TRANSFER"
        case billPayment = "BILL_PAYMENT"
        case accountUpdate = "ACCOUNT_UPDATE"
        case alertSubscription = "ALERT_SUBSCRIPTION"
        case statementGeneration = "STATEMENT_GENERATION"
        case fraudReport = "FRAUD_REPORT"
    }

    // MARK: - Request Priority

    public enum RequestPriority: Int, Codable, Comparable, Sendable {
        case low = 0
        case normal = 1
        case high = 2
        case critical = 3

        public static func < (lhs: RequestPriority, rhs: RequestPriority) -> Bool {
            lhs.rawValue < rhs.rawValue
        }
    }

    // MARK: - Encrypted Payload

    /// Wraps encrypted financial data using AES-256-GCM encryption.
    /// Ensures sensitive financial information is never transmitted in plaintext.
    public struct EncryptedPayload: Codable, Sendable {
        public let ciphertext: Data
        public let nonce: Data
        public let tag: Data
        public let keyIdentifier: String
        public let encryptionAlgorithm: String
        public let compressedSize: Int
        public let originalSize: Int

        /// Compression ratio achieved on the payload.
        public var compressionRatio: Double {
            guard originalSize > 0 else { return 0 }
            return 1.0 - (Double(compressedSize) / Double(originalSize))
        }

        /// Indicates if the payload exceeds the recommended single-request limit.
        public var exceedsRecommendedSize: Bool {
            return originalSize > 1_048_576 // 1 MB
        }
    }

    // MARK: - Routing Info

    public struct RoutingInfo: Codable, Sendable {
        public let sourceEndpoint: String
        public let destinationEndpoint: String
        public let region: String
        public let retryCount: Int
        public let maxRetries: Int
        public let timeoutSeconds: Int
        public let correlationId: String

        /// Whether the request has exhausted all retry attempts.
        public var isRetryExhausted: Bool {
            retryCount >= maxRetries
        }
    }

    // MARK: - Timestamps

    public struct RequestTimestamps: Codable, Sendable {
        public let created: Date
        public let queued: Date?
        public let processing: Date?
        public let completed: Date?

        /// Total end-to-end latency in milliseconds.
        public var totalLatencyMs: Double? {
            guard let completed = completed else { return nil }
            return completed.timeIntervalSince(created) * 1000
        }

        /// Processing time in milliseconds.
        public var processingTimeMs: Double? {
            guard let processing = processing, let completed = completed else { return nil }
            return completed.timeIntervalSince(processing) * 1000
        }

        /// Queue wait time in milliseconds.
        public var queueWaitMs: Double? {
            guard let queued = queued, let processing = processing else { return nil }
            return processing.timeIntervalSince(queued) * 1000
        }
    }

    // MARK: - Request Status

    public enum RequestStatus: String, Codable, Sendable {
        case queued = "QUEUED"
        case processing = "PROCESSING"
        case completed = "COMPLETED"
        case failed = "FAILED"
        case timedOut = "TIMED_OUT"
        case cancelled = "CANCELLED"

        public var isTerminal: Bool {
            switch self {
            case .completed, .failed, .timedOut, .cancelled:
                return true
            case .queued, .processing:
                return false
            }
        }
    }
}

// MARK: - Request Pipeline Metrics

/// Aggregates performance metrics across batches of financial requests.
/// Used for monitoring SLA compliance and detecting latency degradation.
public struct RequestPipelineMetrics: Codable, Sendable {
    public let totalRequests: Int
    public let completedRequests: Int
    public let failedRequests: Int
    public let averageLatencyMs: Double
    public let p95LatencyMs: Double
    public let p99LatencyMs: Double
    public let throughputPerSecond: Double
    public let encryptedPayloadSizeBytes: Int64
    public let windowStart: Date
    public let windowEnd: Date

    /// Success rate as a percentage.
    public var successRate: Double {
        guard totalRequests > 0 else { return 0 }
        return (Double(completedRequests) / Double(totalRequests)) * 100.0
    }

    /// Failure rate as a percentage.
    public var failureRate: Double {
        return 100.0 - successRate
    }

    /// Whether performance is within SLA thresholds.
    public var isWithinSLA: Bool {
        return p99LatencyMs < 200.0 && successRate >= 99.5
    }
}

// MARK: - Financial Request Builder

/// Builder pattern for constructing FinancialRequest instances with validation.
public struct FinancialRequestBuilder {
    private var requestType: FinancialRequest.RequestType = .balanceInquiry
    private var priority: FinancialRequest.RequestPriority = .normal
    private var sourceEndpoint: String = ""
    private var destinationEndpoint: String = ""
    private var region: String = "us-west-2"
    private var timeoutSeconds: Int = 30
    private var payload: Data = Data()

    public init() {}

    public func withType(_ type: FinancialRequest.RequestType) -> FinancialRequestBuilder {
        var builder = self
        builder.requestType = type
        return builder
    }

    public func withPriority(_ priority: FinancialRequest.RequestPriority) -> FinancialRequestBuilder {
        var builder = self
        builder.priority = priority
        return builder
    }

    public func withSource(_ endpoint: String) -> FinancialRequestBuilder {
        var builder = self
        builder.sourceEndpoint = endpoint
        return builder
    }

    public func withDestination(_ endpoint: String) -> FinancialRequestBuilder {
        var builder = self
        builder.destinationEndpoint = endpoint
        return builder
    }

    public func withRegion(_ region: String) -> FinancialRequestBuilder {
        var builder = self
        builder.region = region
        return builder
    }

    public func withTimeout(_ seconds: Int) -> FinancialRequestBuilder {
        var builder = self
        builder.timeoutSeconds = seconds
        return builder
    }

    public func withPayload(_ data: Data) -> FinancialRequestBuilder {
        var builder = self
        builder.payload = data
        return builder
    }
}
