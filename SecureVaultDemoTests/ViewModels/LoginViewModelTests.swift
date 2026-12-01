//
//  LoginViewModelTests.swift
//  SecureVaultDemoTests
//
//  Created by hamza Ahmed on 2026-11-30.
//

import Foundation
import Testing
@testable import SecureVaultDemo
@MainActor

struct LoginViewModelTests {
    
    @Test("Login success clear the error and trugger onLoginSuccess")
    func login_whenUseCaseSucceeds_triggerSuccessCallBack() async throws {
        let loginUseCase =  FakeLoginUseCase()
        let enableBiometricLoginUseCase = FakeEnableBiometricLoginUseCase()
        var successCalled = false
        let sut = LoginViewModel(loginUseCase: loginUseCase, enableBiometricLoginUseCase: enableBiometricLoginUseCase, onLoginSuccess: { successCalled = true })
        sut.email = "demo@test.com"
        sut.password = "password123"
        
        await sut.login()
        
        #expect(successCalled == true)
        #expect(sut.errorMessage == nil)
        #expect(loginUseCase.emailReceived == "demo@test.com")
    }
    
    
    @Test("Login failure sets an error message and does not trigger success")
    func login_whenUseCaseFails_setsErrorMessage() async throws {
        let loginUseCase = FakeLoginUseCase()
        let enableBiometricLoginUseCase = FakeEnableBiometricLoginUseCase()

        loginUseCase.executeResult = .failure(LoginError.invalidCredentials)
        var successCalled = false
        let sut = LoginViewModel(loginUseCase: loginUseCase, enableBiometricLoginUseCase: enableBiometricLoginUseCase, onLoginSuccess: { successCalled = true })

        await sut.login()

        #expect(successCalled == false)
        #expect(sut.errorMessage != nil)
    }
}
