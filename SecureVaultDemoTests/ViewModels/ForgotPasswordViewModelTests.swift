//
//  ForgotPasswordViewModelTests.swift
//  SecureVaultDemo
//
//  Created by hamza Ahmed on 2026-12-01.
//

import Foundation
import Testing
@testable import SecureVaultDemo
@MainActor

struct ForgotPasswordViewModelTests {

    @Test("Success: sends the typed email, flips didSendResetEmail, clears error, stops loading")
    func submit_whenUseCaseSucceeds() async {
        let spy = SpyForgotPasswordUseCase()
        let sut = ForgotPasswordViewModel(forgotPasswordUseCase: spy)
        sut.email = "hamza@example.com"

        await sut.submit()

        #expect(spy.executeCallCount == 1)
        #expect(spy.receivedEmail == "hamza@example.com")
        #expect(sut.didSendResetEmail == true)
        #expect(sut.errorMessage == nil)
        #expect(sut.isLoading == false)
    }

    @Test("A stale error from a previous attempt is cleared out on the next, successful submit")
    func submit_clearsOldErrorMessageOnSuccess() async {
        let spy = SpyForgotPasswordUseCase()
        let sut = ForgotPasswordViewModel(forgotPasswordUseCase: spy)
        sut.errorMessage = "Some leftover error from last time"

        await sut.submit()

        #expect(sut.errorMessage == nil)
    }

    @Test("Each known ForgotPasswordError maps to its own specific message",
          arguments: [
            (ForgotPasswordError.networkUnavailable, "No internet connection"),
            (ForgotPasswordError.serverError, "Server error. Please try again later."),
            (ForgotPasswordError.unknown, "Something went wrong. Please try again."),
          ])
    func submit_whenUseCaseThrowsKnownError(error: ForgotPasswordError, expectedMessage: String) async {
        let spy = SpyForgotPasswordUseCase()
        spy.errorToThrow = error
        let sut = ForgotPasswordViewModel(forgotPasswordUseCase: spy)

        await sut.submit()

        #expect(sut.errorMessage == expectedMessage)
        #expect(sut.didSendResetEmail == false)
    }

    @Test("An error outside the known enum falls through to the generic fallback message")
    func submit_whenUseCaseThrowsUnexpectedError() async {
        struct SomeOtherError: Error {}
        let spy = SpyForgotPasswordUseCase()
        spy.errorToThrow = SomeOtherError()
        let sut = ForgotPasswordViewModel(forgotPasswordUseCase: spy)

        await sut.submit()

        #expect(sut.errorMessage == "Something went wrong. Please try again")
        #expect(sut.didSendResetEmail == false)
    }
}
