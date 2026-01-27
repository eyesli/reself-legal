//
//  LockScreenView.swift
//  ReSelf
//
//  锁屏视图 - Face ID / Touch ID 解锁
//

import SwiftUI

struct LockScreenView: View {
    @Binding var isUnlocked: Bool
    @State private var isAuthenticating = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var animateIcon = false
    
    private let biometricService = BiometricService.shared
    
    var body: some View {
        ZStack {
            // 背景
            LinearGradient(
                colors: [Color.backgroundDark, Color.backgroundCard],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // Logo
                VStack(spacing: 16) {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(LinearGradient.primaryGradient)
                        .scaleEffect(animateIcon ? 1.1 : 1.0)
                        .animation(
                            Animation.easeInOut(duration: 2)
                                .repeatForever(autoreverses: true),
                            value: animateIcon
                        )
                    
                    Text("ReSelf")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(.textPrimary)
                    
                    Text("自律成长助手")
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)
                }
                
                Spacer()
                
                // 解锁按钮
                VStack(spacing: 20) {
                    Button(action: authenticate) {
                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(Color.backgroundCard)
                                    .frame(width: 80, height: 80)
                                    .overlay(
                                        Circle()
                                            .stroke(LinearGradient.primaryGradient, lineWidth: 2)
                                    )
                                
                                if isAuthenticating {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .primaryCyan))
                                        .scaleEffect(1.5)
                                } else {
                                    Image(systemName: biometricService.biometricIcon)
                                        .font(.system(size: 36))
                                        .foregroundColor(.primaryCyan)
                                }
                            }
                            
                            Text("使用 \(biometricService.biometricTypeName) 解锁")
                                .font(.subheadline)
                                .foregroundColor(.textSecondary)
                        }
                    }
                    .disabled(isAuthenticating)
                    
                    // 使用密码解锁
                    Button(action: authenticateWithPasscode) {
                        Text("使用密码解锁")
                            .font(.footnote)
                            .foregroundColor(.textMuted)
                    }
                }
                
                Spacer()
                    .frame(height: 60)
            }
            .padding()
        }
        .alert("验证失败", isPresented: $showError) {
            Button("重试", action: authenticate)
            Button("使用密码", action: authenticateWithPasscode)
            Button("取消", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
        .onAppear {
            animateIcon = true
            // 自动触发验证
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                authenticate()
            }
        }
    }
    
    private func authenticate() {
        isAuthenticating = true
        
        Task {
            let result = await biometricService.authenticate()
            
            await MainActor.run {
                isAuthenticating = false
                
                switch result {
                case .success(let success):
                    if success {
                        withAnimation {
                            isUnlocked = true
                        }
                        HapticService.shared.success()
                    }
                case .failure(let error):
                    errorMessage = error.localizedDescription
                    showError = true
                    HapticService.shared.error()
                }
            }
        }
    }
    
    private func authenticateWithPasscode() {
        isAuthenticating = true
        
        Task {
            let result = await biometricService.authenticateWithPasscode()
            
            await MainActor.run {
                isAuthenticating = false
                
                switch result {
                case .success(let success):
                    if success {
                        withAnimation {
                            isUnlocked = true
                        }
                        HapticService.shared.success()
                    }
                case .failure(let error):
                    errorMessage = error.localizedDescription
                    showError = true
                    HapticService.shared.error()
                }
            }
        }
    }
}

#Preview {
    LockScreenView(isUnlocked: .constant(false))
}
