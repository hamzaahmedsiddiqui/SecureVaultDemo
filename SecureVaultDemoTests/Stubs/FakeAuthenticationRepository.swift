//
//  FakeAuthenticationRepository.swift
//  SecureVaultDemoTests
//
//  Created by hamza Ahmed on 2026-11-19.
//

import Foundation
@testable import SecureVaultDemo

nonisolated final class FakeAuthenticationRepository: AuthenticationRepositoryProtocol, @unchecked Sendable {
    var forgotPasswordResult: Result<Void, ForgotPasswordError> = .success(())
    private(set) var forgotPasswordEmailReceived: String?
  
    
    var loginResult: Result<AuthSession, Error> = .success(AuthSession(accessToken: "", refreshToken: "", expiresAt: Date()))
    private(set) var loginEmailReceived: String?
    private(set) var loginPasswordReceived: String?
    
    var signUpResult: Result<AuthSession, Error> = .success(AuthSession(accessToken: "", refreshToken: "", expiresAt: Date()))
    private(set) var signUpEmailReceived: String?
    private(set) var signUpPasswordReceived: String?
    
    func forgotPassword(email: String) async throws {
        forgotPasswordEmailReceived = email
        try forgotPasswordResult.get()
    }
    
    func login(email: String, password: String) async throws -> AuthSession {
        loginEmailReceived = email
        loginPasswordReceived = password
        return try loginResult.get()
    }
    
    func signUp(email: String, password: String) async throws -> AuthSession {
        signUpEmailReceived = email
        signUpPasswordReceived = password
        return try signUpResult.get()
    }
}
