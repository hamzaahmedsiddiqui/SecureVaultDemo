//
//  SignUpUseCaseTests.swift
//  SecureVaultDemo
//
//  Created by hamza Ahmed on 2026-11-28.
//
import Testing
import Foundation
@testable import SecureVaultDemo


struct SignUpUseCaseTests {
    private let repository = FakeAuthenticationRepository()
    private let keychainService = FakeKeychainService()
    private let sessionManager: SessionManager

    init() {
        sessionManager = SessionManager(keychainService: keychainService)
    }

    @Test("Sign up succeeds, forwards credentials, and saves the exact session returned")
    func execute_whenSignUpSucceeds_savesReturnedSession() async throws {
        let authSession = AuthSession(accessToken: "testToken", refreshToken: "testRefresh", expiresAt: Date(timeIntervalSince1970: 2_000_000_000))
        repository.signUpResult = .success(authSession)
        let sut = SignUpUseCase(repository: repository, sessionManager: sessionManager)

        let result = try await sut.execute(email: "demo@test.com", password: "password123")

        #expect(result.accessToken == authSession.accessToken)
        #expect(repository.signUpEmailReceived == "demo@test.com")
        #expect(repository.signUpPasswordReceived == "password123")
        let savedToken = try await sessionManager.getCurrentAccessToken()
        #expect(savedToken == authSession.accessToken)
    }

    @Test("Sign up failure propagates the error and saves nothing")
    func execute_whenSignUpFails_savesNothing() async throws {
        repository.signUpResult = .failure(SignUpError.emailAlreadyInUse)
        let sut = SignUpUseCase(repository: repository, sessionManager: sessionManager)

        await #expect(throws: SignUpError.self) {
            try await sut.execute(email: "demo@test.com", password: "password123")
        }
        let hasSession = try await sessionManager.hasSavedSession()
        #expect(hasSession == false)
    }

    @Test("Sign up succeeds but saving the session fails, and the error propagates")
    func execute_whenSavingFails_propagatesError() async throws {
        let authSession = AuthSession(accessToken: "testToken", refreshToken: "testRefresh", expiresAt: Date())
        repository.signUpResult = .success(authSession)
        keychainService.saveError = KeychainError.unableToSave(errSecIO)
        let sut = SignUpUseCase(repository: repository, sessionManager: sessionManager)

        await #expect(throws: KeychainError.self) {
            try await sut.execute(email: "demo@test.com", password: "password123")
        }
    }
}
