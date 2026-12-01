//
//  SpyForgotPasswordUseCase.swift
//  SecureVaultDemo
//
//  Created by hamza Ahmed on 2026-12-01.
//

import Testing
@testable import SecureVaultDemo

final class SpyForgotPasswordUseCase: ForgotPasswordUseCaseProtocol {
    private(set) var receivedEmail: String?
    private(set) var executeCallCount = 0
    var errorToThrow: Error?

    func execute(email: String) async throws {
        executeCallCount += 1
        receivedEmail = email
        if let errorToThrow {
            throw errorToThrow
        }
    }
}
