//
//  RestoreSessionUseCaseTests.swift
//  SecureVaultDemoTests
//
//  Created by hamza Ahmed on 2026-11-24.
//

import Foundation
import Testing
@testable import SecureVaultDemo

struct RestoreSessionUseCaseTests {
    private let biometricPreference = FakeBiometricPreferenceStoring()
    private let biometricAuthenticator = FakeBiometricAuthenticator()
    private let keychainService = FakeKeychainService()
    private let sessionManager: SessionManager

    private let seedSession = AuthSession(accessToken: "token", refreshToken: "refresh", expiresAt: Date(timeIntervalSince1970: 2_000_000_000))

    init() {
        sessionManager = SessionManager(keychainService: keychainService)
    }

    @Test("No saved session returns false immediately")
    func execute_whenNoSavedSession_returnsFalse() async throws {
        let sut = RestoreSessionUseCase(sessionManager: sessionManager, biometricAuthenticator: biometricAuthenticator, biometricPreference: biometricPreference)

        let result = try await sut.execute()

        #expect(result == false)
    }

    @Test("Saved session with biometrics disabled restores without authenticating")
    func execute_whenSessionExistsAndBiometricsOff_restoresDirectly() async throws {
        try await sessionManager.start(with: seedSession)
        biometricPreference.isEnabled = false
        let sut = RestoreSessionUseCase(sessionManager: sessionManager, biometricAuthenticator: biometricAuthenticator, biometricPreference: biometricPreference)

        let result = try await sut.execute()

        #expect(result == true)
    }

    @Test("Saved session with biometrics enabled and successful authentication restores")
    func execute_whenSessionExistsAndBiometricsSucceed_restores() async throws {
        try await sessionManager.start(with: seedSession)
        biometricPreference.isEnabled = true
        biometricAuthenticator.authenticateResult = .success(true)
        let sut = RestoreSessionUseCase(sessionManager: sessionManager, biometricAuthenticator: biometricAuthenticator, biometricPreference: biometricPreference)

        let result = try await sut.execute()

        #expect(result == true)
    }

    @Test("Saved session with biometrics enabled but failed authentication returns false")
    func execute_whenSessionExistsAndBiometricsFail_returnsFalse() async throws {
        try await sessionManager.start(with: seedSession)
        biometricPreference.isEnabled = true
        biometricAuthenticator.authenticateResult = .success(false)
        let sut = RestoreSessionUseCase(sessionManager: sessionManager, biometricAuthenticator: biometricAuthenticator, biometricPreference: biometricPreference)

        let result = try await sut.execute()

        #expect(result == false)
    }

    @Test("Saved session with biometrics enabled and authentication throwing propagates the error")
    func execute_whenBiometricsThrow_propagatesError() async throws {
        try await sessionManager.start(with: seedSession)
        biometricPreference.isEnabled = true
        biometricAuthenticator.authenticateResult = .failure(BiometricsError.notAvailable)
        let sut = RestoreSessionUseCase(sessionManager: sessionManager, biometricAuthenticator: biometricAuthenticator, biometricPreference: biometricPreference)

        await #expect(throws: BiometricsError.self) {
            try await sut.execute()
        }
    }
}
