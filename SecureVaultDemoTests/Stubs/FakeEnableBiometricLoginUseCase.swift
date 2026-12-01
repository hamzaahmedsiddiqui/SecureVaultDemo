//
//  FakeEnableBiometricLoginUseCase.swift
//  SecureVaultDemoTests
//
//  Created by hamza Ahmed on 2026-12-01.
//

import Foundation
@testable import SecureVaultDemo

struct FakeEnableBiometricLoginUseCase: EnableBiometricLoginUseCaseProtocol{
    let success: Bool = false
 
    func execute() async throws -> Bool {
        success
    }
}
