//
//  ForgotPasswordUseCaseTests.swift
//  SecureVaultDemoTests
//
//  Created by hamza Ahmed on 2026-11-19.
//

import Foundation
import Testing
@testable import SecureVaultDemo

struct ForgotPasswordUseCaseTests {

    @Test("Forgot password succeeds and forwards the correct email")
    func execute_whenRepositorySucceeds_forwardsEmail() async throws {
        let repository = FakeAuthenticationRepository()
        let sut = ForgotPasswordUseCase(repository: repository)

        try await sut.execute(email: "hamza@example.com")

        #expect(repository.forgotPasswordEmailReceived == "hamza@example.com")
    }

    @Test("Forgot password failure propagates the error")
    func execute_whenRepositoryThrows_propagatesError() async throws {
        let repository = FakeAuthenticationRepository()
        repository.forgotPasswordResult = .failure(ForgotPasswordError.serverError)
        let sut = ForgotPasswordUseCase(repository: repository)

        await #expect(throws: ForgotPasswordError.self) {
            try await sut.execute(email: "hamza@example.com")
        }
    }
}
