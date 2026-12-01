//
//  MockLogoutUseCase.swift
//  SecureVaultDemo
//
//  Created by hamza Ahmed on 2026-12-01.
//
import Testing
@testable import SecureVaultDemo

final class MockLogoutUseCase: LogoutUseCaseProtocol {
    private(set) var executeCallCount = 0
    var errorToThrow: Error?

    func execute() async throws {
        executeCallCount += 1
        if let errorToThrow {
            throw errorToThrow
        }
    }
}
