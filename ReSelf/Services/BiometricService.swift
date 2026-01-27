//
//  BiometricService.swift
//  ReSelf
//
//  生物识别服务 - Face ID / Touch ID
//

import Foundation
import LocalAuthentication

class BiometricService {
    static let shared = BiometricService()
    
    private init() {}
    
    /// 生物识别类型
    enum BiometricType {
        case none
        case touchID
        case faceID
    }
    
    /// 获取可用的生物识别类型
    var biometricType: BiometricType {
        let context = LAContext()
        var error: NSError?
        
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            return .none
        }
        
        switch context.biometryType {
        case .touchID:
            return .touchID
        case .faceID:
            return .faceID
        case .opticID:
            return .faceID  // 对于 Vision Pro
        case .none:
            return .none
        @unknown default:
            return .none
        }
    }
    
    /// 生物识别类型的显示名称
    var biometricTypeName: String {
        switch biometricType {
        case .none:
            return "不可用"
        case .touchID:
            return "Touch ID"
        case .faceID:
            return "Face ID"
        }
    }
    
    /// 生物识别类型的图标
    var biometricIcon: String {
        switch biometricType {
        case .none:
            return "lock.fill"
        case .touchID:
            return "touchid"
        case .faceID:
            return "faceid"
        }
    }
    
    /// 是否支持生物识别
    var isBiometricAvailable: Bool {
        biometricType != .none
    }
    
    /// 进行生物识别验证
    func authenticate(reason: String = "请验证身份以访问 ReSelf") async -> Result<Bool, Error> {
        let context = LAContext()
        var error: NSError?
        
        // 检查是否支持生物识别
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            if let error = error {
                return .failure(error)
            }
            return .failure(BiometricError.notAvailable)
        }
        
        do {
            let success = try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: reason
            )
            return .success(success)
        } catch {
            return .failure(error)
        }
    }
    
    /// 使用设备密码进行验证（作为后备方案）
    func authenticateWithPasscode(reason: String = "请输入设备密码以访问 ReSelf") async -> Result<Bool, Error> {
        let context = LAContext()
        
        do {
            let success = try await context.evaluatePolicy(
                .deviceOwnerAuthentication,
                localizedReason: reason
            )
            return .success(success)
        } catch {
            return .failure(error)
        }
    }
}

// MARK: - Biometric Errors

enum BiometricError: LocalizedError {
    case notAvailable
    case notEnrolled
    case lockout
    case cancelled
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .notAvailable:
            return "此设备不支持生物识别"
        case .notEnrolled:
            return "未设置生物识别，请在系统设置中启用"
        case .lockout:
            return "生物识别已锁定，请使用设备密码"
        case .cancelled:
            return "验证已取消"
        case .unknown:
            return "发生未知错误"
        }
    }
}

// MARK: - LAError Extension

extension LAError {
    var biometricError: BiometricError {
        switch self.code {
        case .biometryNotAvailable:
            return .notAvailable
        case .biometryNotEnrolled:
            return .notEnrolled
        case .biometryLockout:
            return .lockout
        case .userCancel, .systemCancel, .appCancel:
            return .cancelled
        default:
            return .unknown
        }
    }
}
