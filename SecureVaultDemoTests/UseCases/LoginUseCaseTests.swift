//
//  LoginUseCaseTests.swift
//  SecureVaultDemoTests
//
//  Created by hamza Ahmed on 2026-11-20.
//

import Foundation
import Testing
@testable import SecureVaultDemo

struct LoginUseCaseTests {
    private let repository = FakeAuthenticationRepository()
    private let keychainService = FakeKeychainService()
    private var sessionManager: SessionManager { SessionManager(keychainService: keychainService) }
    

    @Test("Login succeeds, forwards credentials, and saves the exact session returned")
    func execute_whenLoginSucceeds_savesReturnedSession() async throws {
        let authSession = AuthSession(accessToken: "testToken", refreshToken: "testRefresh", expiresAt: Date(timeIntervalSince1970: 2_000_000_000))
        repository.loginResult = .success(authSession)
        let sut = LoginUseCase(repository: repository, sessionManager: sessionManager)

        let result = try await sut.execute(email: "demo@test.com", password: "password123")

        #expect(result.accessToken == authSession.accessToken)
        #expect(repository.loginEmailReceived == "demo@test.com")
        #expect(repository.loginPasswordReceived == "password123")
        let savedToken = try await sessionManager.getCurrentAccessToken()
        #expect(savedToken == authSession.accessToken)
    }

    @Test("Login failure propagates the error and saves nothing")
    func execute_whenLoginFails_savesNothing() async throws {
        repository.loginResult = .failure(LoginError.invalidCredentials)
        let sut = LoginUseCase(repository: repository, sessionManager: sessionManager)

        await #expect(throws: LoginError.self) {
            try await sut.execute(email: "demo@test.com", password: "wrong")
        }
        let hasSession = try await sessionManager.hasSavedSession()
        #expect(hasSession == false)
    }

    @Test("Login succeeds but saving the session fails, and the error propagates")
    func execute_whenSavingFails_propagatesError() async throws {
        let authSession = AuthSession(accessToken: "testToken", refreshToken: "testRefresh", expiresAt: Date())
        repository.loginResult = .success(authSession)
        keychainService.saveError = KeychainError.unableToSave(errSecIO)
        let sut  = LoginUseCase(repository: repository, sessionManager: sessionManager)

        await #expect(throws: KeychainError.self) {
            try await sut.execute(email: "demo@test.com", password: "password123")
        }
    }
}
