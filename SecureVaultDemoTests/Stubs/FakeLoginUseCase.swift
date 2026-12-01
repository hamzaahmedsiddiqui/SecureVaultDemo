//
//  FakeLoginUseCase.swift
//  SecureVaultDemo
//
//  Created by hamza Ahmed on 2026-11-29.
//
import Foundation
@testable import SecureVaultDemo

final class FakeLoginUseCase: LoginUseCaseProtocol {
    var executeResult: Result<AuthSession, Error> = .success(AuthSession(accessToken: "", refreshToken: "", expiresAt: Date()))
    private(set) var emailReceived: String?
    private(set) var passwordReceived: String?

    func execute(email: String, password: String) async throws -> AuthSession {
        emailReceived = email
        passwordReceived = password
        return try executeResult.get()
    }
}
