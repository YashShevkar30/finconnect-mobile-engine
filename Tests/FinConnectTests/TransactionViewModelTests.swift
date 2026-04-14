// EncryptionServiceTests.swift
// FinConnect - Real-Time Mobile Finance Engine
//
// Created by Yash Shevkar
// Copyright © 2026 FinConnect. All rights reserved.

import XCTest
@testable import FinConnect

/// Test suite for EncryptionService covering AES-256-GCM operations, hashing, and key management.
final class EncryptionServiceTests: XCTestCase {

    // MARK: - SHA-256 Hashing Tests

    func testSHA256HashConsistency() async {
        let data = "Hello, FinConnect!".data(using: .utf8)!

        let hash1 = await EncryptionService.shared.sha256Hash(of: data)
        let hash2 = await EncryptionService.shared.sha256Hash(of: data)

        XCTAssertEqual(hash1, hash2, "Same input should produce the same hash")
        XCTAssertEqual(hash1.count, 64, "SHA-256 hash should be 64 hex characters")
    }

    func testSHA256DifferentInputsDifferentHashes() async {
        let data1 = "Input 1".data(using: .utf8)!
        let data2 = "Input 2".data(using: .utf8)!

        let hash1 = await EncryptionService.shared.sha256Hash(of: data1)
        let hash2 = await EncryptionService.shared.sha256Hash(of: data2)

        XCTAssertNotEqual(hash1, hash2, "Different inputs should produce different hashes")
    }

    func testSHA256EmptyData() async {
        let data = Data()
        let hash = await EncryptionService.shared.sha256Hash(of: data)

        XCTAssertFalse(hash.isEmpty, "Hash of empty data should not be empty")
        XCTAssertEqual(hash.count, 64)
    }

    // MARK: - Secure Random Tests

    func testSecureRandomGeneration() async {
        let random1 = await EncryptionService.shared.secureRandom(count: 32)
        let random2 = await EncryptionService.shared.secureRandom(count: 32)

        XCTAssertEqual(random1.count, 32)
        XCTAssertEqual(random2.count, 32)
        XCTAssertNotEqual(random1, random2, "Two random generations should not be equal")
    }

    func testSecureRandomTokenLength() async {
        let token16 = await EncryptionService.shared.secureRandomToken(length: 16)
        let token32 = await EncryptionService.shared.secureRandomToken(length: 32)

        XCTAssertEqual(token16.count, 32, "16-byte token should be 32 hex chars")
        XCTAssertEqual(token32.count, 64, "32-byte token should be 64 hex chars")
    }

    func testSecureRandomTokenUniqueness() async {
        let tokens = await withTaskGroup(of: String.self) { group in
            for _ in 0..<100 {
                group.addTask {
                    await EncryptionService.shared.secureRandomToken()
                }
            }
            var results: [String] = []
            for await token in group {
                results.append(token)
            }
            return results
        }

        let uniqueTokens = Set(tokens)
        XCTAssertEqual(uniqueTokens.count, tokens.count, "All generated tokens should be unique")
    }

    // MARK: - Encryption Error Tests

    func testEncryptionErrorDescriptions() {
        let errors: [EncryptionError] = [
            .keyNotFound("test-key"),
            .encryptionFailed,
            .decryptionFailed,
            .invalidNonce,
            .integrityCheckFailed,
            .keychainStoreFailed(-25300),
            .keyRotationFailed
        ]

        for error in errors {
            XCTAssertNotNil(error.errorDescription, "Error \(error) should have a description")
            XCTAssertFalse(error.errorDescription!.isEmpty)
        }
    }

    func testKeyNotFoundErrorContainsIdentifier() {
        let error = EncryptionError.keyNotFound("my-special-key")
        XCTAssertTrue(error.errorDescription!.contains("my-special-key"))
    }

    // MARK: - Metrics Tests

    func testInitialEncryptionMetrics() {
        let metrics = EncryptionMetrics()

        XCTAssertEqual(metrics.totalEncryptions, 0)
        XCTAssertEqual(metrics.totalDecryptions, 0)
        XCTAssertEqual(metrics.totalBytesEncrypted, 0)
        XCTAssertEqual(metrics.averageEncryptionTimeMs, 0)
        XCTAssertEqual(metrics.averageDecryptionTimeMs, 0)
    }

    func testEncryptionMetricsAverageCalculation() {
        var metrics = EncryptionMetrics()
        metrics.totalEncryptions = 10
        metrics.totalEncryptionTimeMs = 50.0

        XCTAssertEqual(metrics.averageEncryptionTimeMs, 5.0)
    }
}
