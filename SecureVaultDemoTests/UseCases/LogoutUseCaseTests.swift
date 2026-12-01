//
//  LogoutUseCaseTests.swift
//  SecureVaultDemo
//
//  Created by hamza Ahmed on 2026-11-23.
//
import Foundation
import Testing
@testable import SecureVaultDemo

struct LogoutUseCaseTests {
    private let biometricPreference = FakeBiometricPreferenceStoring()
    private let keychainService = FakeKeychainService()
    private var sessionManager: SessionManager { SessionManager(keychainService: keychainService) }

    @Test("Logout succeeds: clears the session and turns off biometric login")
    func execute_whenClearSucceeds_disablesBiometricAndClearsSession() async throws {
        biometricPreference.isEnabled = true
        let sut = LogoutUseCase(sessionManager: sessionManager, biometricPreference: biometricPreference)

        try await sut.execute()

        #expect(biometricPreference.isEnabled == false)
        let hasSession = try await sessionManager.hasSavedSession()
        #expect(hasSession == false)
    }

    @Test("Logout still turns off biometric login even if clearing the session fails")
    func execute_whenClearFails_stillDisablesBiometricAndPropagatesError() async throws {
        biometricPreference.isEnabled = true
        keychainService.deleteError = KeychainError.unableToDelete(errSecIO)
        let sut = LogoutUseCase(sessionManager: sessionManager, biometricPreference: biometricPreference)

        await #expect(throws: KeychainError.self) {
            try await sut.execute()
        }
        #expect(biometricPreference.isEnabled == false)
    }
}
