// NetworkManagerTests.swift
// FinConnect - Real-Time Mobile Finance Engine
//
// Created by Yash Shevkar
// Copyright © 2026 FinConnect. All rights reserved.

import XCTest
@testable import FinConnect

/// Test suite for NetworkManager covering request building, retry logic, and error handling.
final class NetworkManagerTests: XCTestCase {

    // MARK: - API Endpoint Tests

    func testLoginEndpointConfiguration() {
        let endpoint = APIEndpoint.login(email: "test@finconnect.io", password: "password123")

        XCTAssertEqual(endpoint.method, .post)
        XCTAssertEqual(endpoint.path, "/auth/login")
        XCTAssertNotNil(endpoint.body)
        XCTAssertTrue(endpoint.queryParameters.isEmpty)
    }

    func testGetTransactionsEndpointConfiguration() {
        let endpoint = APIEndpoint.getTransactions(accountId: "ACC-001", page: 2, limit: 25)

        XCTAssertEqual(endpoint.method, .get)
        XCTAssertEqual(endpoint.path, "/accounts/ACC-001/transactions")
        XCTAssertEqual(endpoint.queryParameters["page"], "2")
        XCTAssertEqual(endpoint.queryParameters["limit"], "25")
        XCTAssertNil(endpoint.body)
    }

    func testGetAccountEndpointPath() {
        let endpoint = APIEndpoint.getAccount(id: "ACC-123")

        XCTAssertEqual(endpoint.path, "/accounts/ACC-123")
        XCTAssertEqual(endpoint.method, .get)
    }

    func testSearchTransactionsWithFilters() {
        let filters = APIEndpoint.TransactionFilters(
            categories: ["GROCERIES", "DINING"],
            minAmount: 10.0,
            maxAmount: 500.0,
            status: "COMPLETED",
            type: nil
        )
        let endpoint = APIEndpoint.searchTransactions(query: "coffee", filters: filters)

        XCTAssertEqual(endpoint.method, .get)
        XCTAssertEqual(endpoint.queryParameters["q"], "coffee")
        XCTAssertEqual(endpoint.queryParameters["categories"], "GROCERIES,DINING")
        XCTAssertEqual(endpoint.queryParameters["min_amount"], "10.0")
        XCTAssertEqual(endpoint.queryParameters["max_amount"], "500.0")
    }

    func testSpendingAnalyticsEndpoint() {
        let endpoint = APIEndpoint.getSpendingAnalytics(
            accountId: "ACC-001",
            period: .month
        )

        XCTAssertEqual(endpoint.path, "/accounts/ACC-001/analytics/spending")
        XCTAssertEqual(endpoint.queryParameters["period"], "30d")
    }

    func testSubmitFinancialRequestHasIdempotencyKey() {
        let endpoint = APIEndpoint.submitFinancialRequest(request: [:])

        XCTAssertFalse(endpoint.headers.isEmpty)
        XCTAssertNotNil(endpoint.headers["X-Idempotency-Key"])
    }

    func testEndpointCacheKeys() {
        let endpoint1 = APIEndpoint.getTransactions(accountId: "ACC-001", page: 1, limit: 20)
        let endpoint2 = APIEndpoint.getTransactions(accountId: "ACC-001", page: 1, limit: 20)
        let endpoint3 = APIEndpoint.getTransactions(accountId: "ACC-002", page: 1, limit: 20)

        XCTAssertEqual(endpoint1.cacheKey, endpoint2.cacheKey)
        XCTAssertNotEqual(endpoint1.cacheKey, endpoint3.cacheKey)
    }

    func testRefreshTokenEndpoint() {
        let endpoint = APIEndpoint.refreshToken(token: "refresh-token-xyz")

        XCTAssertEqual(endpoint.method, .post)
        XCTAssertEqual(endpoint.path, "/auth/refresh")
        XCTAssertNotNil(endpoint.body)
    }

    func testCategorizeTransactionEndpoint() {
        let endpoint = APIEndpoint.categorizeTransaction(id: "TXN-001", category: "DINING")

        XCTAssertEqual(endpoint.method, .put)
        XCTAssertEqual(endpoint.path, "/transactions/TXN-001/category")
    }

    func testCashFlowForecastEndpoint() {
        let endpoint = APIEndpoint.getCashFlowForecast(accountId: "ACC-001", days: 30)

        XCTAssertEqual(endpoint.queryParameters["days"], "30")
        XCTAssertEqual(endpoint.method, .get)
    }

    // MARK: - Network Error Tests

    func testNetworkErrorDescriptions() {
        let errors: [NetworkError] = [
            .invalidURL("/bad-url"),
            .invalidResponse,
            .unauthorized,
            .tokenRefreshFailed,
            .rateLimited,
            .serverError(statusCode: 503),
            .timeout,
            .noConnection
        ]

        for error in errors {
            XCTAssertNotNil(error.errorDescription, "Error \(error) should have a description")
            XCTAssertFalse(error.errorDescription!.isEmpty)
        }
    }

    func testServerErrorIncludesStatusCode() {
        let error = NetworkError.serverError(statusCode: 502)
        XCTAssertTrue(error.errorDescription!.contains("502"))
    }

    // MARK: - AnyEncodable Tests

    func testAnyEncodableWithDictionary() throws {
        let value = AnyEncodable(["key": "value", "number": "42"])
        let data = try JSONEncoder().encode(value)
        let decoded = try JSONSerialization.jsonObject(with: data) as? [String: String]

        XCTAssertEqual(decoded?["key"], "value")
        XCTAssertEqual(decoded?["number"], "42")
    }

    // MARK: - HTTP Method Tests

    func testHTTPMethodRawValues() {
        XCTAssertEqual(HTTPMethod.get.rawValue, "GET")
        XCTAssertEqual(HTTPMethod.post.rawValue, "POST")
        XCTAssertEqual(HTTPMethod.put.rawValue, "PUT")
        XCTAssertEqual(HTTPMethod.patch.rawValue, "PATCH")
        XCTAssertEqual(HTTPMethod.delete.rawValue, "DELETE")
    }
}
