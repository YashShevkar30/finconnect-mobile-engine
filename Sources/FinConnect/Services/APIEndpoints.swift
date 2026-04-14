// APIEndpoints.swift
// FinConnect - Real-Time Mobile Finance Engine
//
// Created by Yash Shevkar
// Copyright © 2026 FinConnect. All rights reserved.

import Foundation

/// Defines all REST API endpoints for the FinConnect backend.
/// Establishes type-safe, bidirectional data pipelines handling ~345GB daily payloads.
public enum APIEndpoint {

    // MARK: - Authentication
    case login(email: String, password: String)
    case register(email: String, password: String, firstName: String, lastName: String)
    case refreshToken(token: String)
    case logout

    // MARK: - User
    case getUserProfile
    case updateUserProfile(updates: [String: String])
    case updatePreferences(preferences: [String: Any])

    // MARK: - Accounts
    case getAccounts
    case getAccount(id: String)
    case getAccountBalance(id: String)
    case linkAccount(institutionId: String, credentials: [String: String])

    // MARK: - Transactions
    case getTransactions(accountId: String, page: Int, limit: Int)
    case getTransaction(id: String)
    case searchTransactions(query: String, filters: TransactionFilters?)
    case getTransactionsByDateRange(accountId: String, from: Date, to: Date)
    case categorizeTransaction(id: String, category: String)

    // MARK: - Analytics
    case getSpendingAnalytics(accountId: String, period: AnalyticsPeriod)
    case getCategoryBreakdown(accountId: String, period: AnalyticsPeriod)
    case getCashFlowForecast(accountId: String, days: Int)
    case getMonthlyTrends(accountId: String, months: Int)

    // MARK: - Financial Requests
    case submitFinancialRequest(request: [String: Any])
    case getRequestStatus(id: String)
    case cancelRequest(id: String)

    // MARK: - Supporting Types

    public struct TransactionFilters: Codable {
        public let categories: [String]?
        public let minAmount: Double?
        public let maxAmount: Double?
        public let status: String?
        public let type: String?
    }

    public enum AnalyticsPeriod: String, Codable {
        case day = "1d"
        case week = "7d"
        case month = "30d"
        case quarter = "90d"
        case year = "365d"
    }
}

// MARK: - Endpoint Configuration

extension APIEndpoint {

    /// HTTP method for the endpoint.
    public var method: HTTPMethod {
        switch self {
        case .login, .register, .refreshToken, .linkAccount,
             .submitFinancialRequest:
            return .post
        case .updateUserProfile, .updatePreferences, .categorizeTransaction:
            return .put
        case .logout, .cancelRequest:
            return .delete
        default:
            return .get
        }
    }

    /// URL path relative to the base URL.
    public var path: String {
        switch self {
        // Auth
        case .login: return "/auth/login"
        case .register: return "/auth/register"
        case .refreshToken: return "/auth/refresh"
        case .logout: return "/auth/logout"

        // User
        case .getUserProfile: return "/user/profile"
        case .updateUserProfile: return "/user/profile"
        case .updatePreferences: return "/user/preferences"

        // Accounts
        case .getAccounts: return "/accounts"
        case .getAccount(let id): return "/accounts/\(id)"
        case .getAccountBalance(let id): return "/accounts/\(id)/balance"
        case .linkAccount: return "/accounts/link"

        // Transactions
        case .getTransactions(let accountId, _, _): return "/accounts/\(accountId)/transactions"
        case .getTransaction(let id): return "/transactions/\(id)"
        case .searchTransactions: return "/transactions/search"
        case .getTransactionsByDateRange(let accountId, _, _): return "/accounts/\(accountId)/transactions/range"
        case .categorizeTransaction(let id, _): return "/transactions/\(id)/category"

        // Analytics
        case .getSpendingAnalytics(let accountId, _): return "/accounts/\(accountId)/analytics/spending"
        case .getCategoryBreakdown(let accountId, _): return "/accounts/\(accountId)/analytics/categories"
        case .getCashFlowForecast(let accountId, _): return "/accounts/\(accountId)/analytics/forecast"
        case .getMonthlyTrends(let accountId, _): return "/accounts/\(accountId)/analytics/trends"

        // Financial Requests
        case .submitFinancialRequest: return "/requests"
        case .getRequestStatus(let id): return "/requests/\(id)"
        case .cancelRequest(let id): return "/requests/\(id)"
        }
    }

    /// Request body as encodable dictionary.
    public var body: AnyEncodable? {
        switch self {
        case .login(let email, let password):
            return AnyEncodable(["email": email, "password": password])
        case .register(let email, let password, let firstName, let lastName):
            return AnyEncodable([
                "email": email,
                "password": password,
                "first_name": firstName,
                "last_name": lastName
            ])
        case .refreshToken(let token):
            return AnyEncodable(["refresh_token": token])
        case .updateUserProfile(let updates):
            return AnyEncodable(updates)
        case .categorizeTransaction(_, let category):
            return AnyEncodable(["category": category])
        default:
            return nil
        }
    }

    /// Query parameters for GET requests.
    public var queryParameters: [String: String] {
        switch self {
        case .getTransactions(_, let page, let limit):
            return ["page": "\(page)", "limit": "\(limit)"]
        case .searchTransactions(let query, let filters):
            var params = ["q": query]
            if let filters = filters {
                if let cats = filters.categories { params["categories"] = cats.joined(separator: ",") }
                if let min = filters.minAmount { params["min_amount"] = "\(min)" }
                if let max = filters.maxAmount { params["max_amount"] = "\(max)" }
                if let status = filters.status { params["status"] = status }
            }
            return params
        case .getTransactionsByDateRange(_, let from, let to):
            return ["from": from.iso8601String, "to": to.iso8601String]
        case .getSpendingAnalytics(_, let period):
            return ["period": period.rawValue]
        case .getCategoryBreakdown(_, let period):
            return ["period": period.rawValue]
        case .getCashFlowForecast(_, let days):
            return ["days": "\(days)"]
        case .getMonthlyTrends(_, let months):
            return ["months": "\(months)"]
        default:
            return [:]
        }
    }

    /// Custom headers for specific endpoints.
    public var headers: [String: String] {
        switch self {
        case .submitFinancialRequest:
            return ["X-Idempotency-Key": UUID().uuidString]
        default:
            return [:]
        }
    }

    /// Cache key for request deduplication.
    public var cacheKey: String {
        return "\(method.rawValue):\(path):\(queryParameters.sorted(by: { $0.key < $1.key }).map { "\($0.key)=\($0.value)" }.joined(separator: "&"))"
    }
}

// MARK: - HTTP Method

public enum HTTPMethod: String, Sendable {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case patch = "PATCH"
    case delete = "DELETE"
}

// MARK: - AnyEncodable

/// Type-erased Encodable wrapper for heterogeneous request bodies.
public struct AnyEncodable: Encodable {
    private let encodeClosure: (Encoder) throws -> Void

    public init<T: Encodable>(_ value: T) {
        self.encodeClosure = { encoder in
            try value.encode(to: encoder)
        }
    }

    public func encode(to encoder: Encoder) throws {
        try encodeClosure(encoder)
    }
}

// MARK: - API Response Wrappers

/// Standard paginated API response envelope.
public struct PaginatedResponse<T: Decodable>: Decodable {
    public let data: [T]
    public let pagination: PaginationInfo
    public let requestId: String

    public struct PaginationInfo: Decodable {
        public let page: Int
        public let limit: Int
        public let totalItems: Int
        public let totalPages: Int
        public let hasMore: Bool
    }
}

/// Standard single-item API response envelope.
public struct APIResponse<T: Decodable>: Decodable {
    public let data: T
    public let requestId: String
    public let timestamp: String
}

/// API error response from the server.
public struct APIErrorResponse: Decodable {
    public let error: ErrorDetail

    public struct ErrorDetail: Decodable {
        public let code: String
        public let message: String
        public let details: [String: String]?
    }
}
