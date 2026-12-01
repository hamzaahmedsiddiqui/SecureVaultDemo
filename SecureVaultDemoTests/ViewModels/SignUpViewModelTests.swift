//
//  SignUpViewModelTests.swift
//  SecureVaultDemo
//
//  Created by hamza Ahmed on 2026-12-01.
//

import Foundation
import Testing
@testable import SecureVaultDemo
@MainActor

struct SignUpViewModelTests {

    @Test("Mismatched passwords: use case is never called, and the mismatch message is shown")
    func signUp_whenPasswordsDontMatch_neverCallsUseCase() async {
        let spy = SpySignUpUseCase()
        let sut = SignUpViewModel(useCase: spy, onSignUpSuccess: {})
        sut.password = "Password123"
        sut.confirmPassword = "Different456"

        await sut.signUp()

        #expect(spy.executeCallCount == 0)
        #expect(sut.errorMessage == "Password do not match")
        #expect(sut.isLoading == false)
    }

    @Test("Success: passes email and password through, fires onSignUpSuccess, clears error")
    func signUp_whenUseCaseSucceeds() async {
        let spy = SpySignUpUseCase()
        var onSuccessCallCount = 0
        let sut = SignUpViewModel(useCase: spy, onSignUpSuccess: { onSuccessCallCount += 1 })
        sut.email = "hamza@example.com"
        sut.password = "Password123"
        sut.confirmPassword = "Password123"

        await sut.signUp()

        #expect(spy.executeCallCount == 1)
        #expect(spy.receivedEmail == "hamza@example.com")
        #expect(spy.receivedPassword == "Password123")
        #expect(onSuccessCallCount == 1)
        #expect(sut.errorMessage == nil)
        #expect(sut.isLoading == false)
    }

    @Test("Each known SignUpError maps to its own specific message",
          arguments: [
            (SignUpError.emailAlreadyInUse, "This email is already registered"),
            (SignUpError.weakPassword, "Password must be at least 8 characters"),
            (SignUpError.networkUnavailable, "No internet connection"),
            (SignUpError.serverError, "Server error. Please try again later."),
            (SignUpError.unknown, "Something went wrong. Please try again."),
          ])
    func signUp_whenUseCaseThrowsKnownError(error: SignUpError, expectedMessage: String) async {
        let spy = SpySignUpUseCase()
        spy.errorToThrow = error
        var onSuccessCallCount = 0
        let sut = SignUpViewModel(useCase: spy, onSignUpSuccess: { onSuccessCallCount += 1 })
        sut.password = "Password123"
        sut.confirmPassword = "Password123"

        await sut.signUp()

        #expect(sut.errorMessage == expectedMessage)
        #expect(onSuccessCallCount == 0)
    }

    @Test("An error outside the known enum falls through to the generic fallback message")
    func signUp_whenUseCaseThrowsUnexpectedError() async {
        struct SomeOtherError: Error {}
        let spy = SpySignUpUseCase()
        spy.errorToThrow = SomeOtherError()
        let sut = SignUpViewModel(useCase: spy, onSignUpSuccess: {})
        sut.password = "Password123"
        sut.confirmPassword = "Password123"

        await sut.signUp()

        #expect(sut.errorMessage == "Something went wrong. Please try again")
    }
}
