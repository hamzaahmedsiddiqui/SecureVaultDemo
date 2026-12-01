//
//  DashboardViewModelTests.swift
//  SecureVaultDemo
//
//  Created by hamza Ahmed on 2026-12-01.
//

import Foundation
import Testing
@testable import SecureVaultDemo
@MainActor

struct DashboardViewModelTests {

    @Test("Successful logout: use case runs once, no error message, onLogout fires")
    func logout_whenUseCaseSucceeds() async {
        let mockUseCase = MockLogoutUseCase()
        var onLogoutCallCount = 0
        let sut = DashboardViewModel(logoutUseCase: mockUseCase, onLogout: { onLogoutCallCount += 1 })

        await sut.logout()

        #expect(mockUseCase.executeCallCount == 1)
        #expect(sut.errorMessage == nil)
        #expect(onLogoutCallCount == 1)
    }

    @Test("Failed logout: still signs the user out locally, and surfaces a message")
    func logout_whenUseCaseThrows() async {
        struct DummyError: Error {}
        let mockUseCase = MockLogoutUseCase()
        mockUseCase.errorToThrow = DummyError()
        var onLogoutCallCount = 0
        let sut = DashboardViewModel(logoutUseCase: mockUseCase, onLogout: { onLogoutCallCount += 1 })

        await sut.logout()

        #expect(mockUseCase.executeCallCount == 1)
        #expect(sut.errorMessage == "Logout couldn't fully complete, but you've been signed out.")
        #expect(onLogoutCallCount == 1)   // <- the one that actually matters most
    }
}
