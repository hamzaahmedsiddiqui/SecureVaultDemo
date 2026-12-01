//
//  SpySignUpUseCase.swift
//  SecureVaultDemo
//
//  Created by hamza Ahmed on 2026-12-01.
//
import Foundation
import Testing
@testable import SecureVaultDemo

final class SpySignUpUseCase: SignUpUseCaseProtocol {
    private(set) var executeCallCount = 0
    private(set) var receivedEmail: String?
    private(set) var receivedPassword: String?
    var errorToThrow: Error?
    var sessionToReturn: AuthSession = AuthSession(accessToken: "", refreshToken: "", expiresAt: Date())
    
    func execute(email: String, password: String) async throws -> AuthSession {
        executeCallCount += 1
        receivedEmail = email
        receivedPassword = password
        if let errorToThrow {
            throw errorToThrow
        }
        return sessionToReturn
    }
}
