//
//  HapticService.swift
//  ReSelf
//
//  触觉反馈服务
//

import UIKit

class HapticService {
    static let shared = HapticService()
    
    private init() {}
    
    // MARK: - Impact Feedback
    
    /// 轻触反馈
    func lightImpact() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        generator.impactOccurred()
    }
    
    /// 中等触反馈
    func mediumImpact() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.prepare()
        generator.impactOccurred()
    }
    
    /// 重触反馈
    func heavyImpact() {
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.prepare()
        generator.impactOccurred()
    }
    
    /// 柔和触反馈
    func softImpact() {
        let generator = UIImpactFeedbackGenerator(style: .soft)
        generator.prepare()
        generator.impactOccurred()
    }
    
    /// 刚性触反馈
    func rigidImpact() {
        let generator = UIImpactFeedbackGenerator(style: .rigid)
        generator.prepare()
        generator.impactOccurred()
    }
    
    // MARK: - Notification Feedback
    
    /// 成功反馈
    func success() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.success)
    }
    
    /// 警告反馈
    func warning() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.warning)
    }
    
    /// 错误反馈
    func error() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.error)
    }
    
    // MARK: - Selection Feedback
    
    /// 选择变化反馈
    func selectionChanged() {
        let generator = UISelectionFeedbackGenerator()
        generator.prepare()
        generator.selectionChanged()
    }
    
    // MARK: - Custom Patterns
    
    /// 成就解锁反馈
    func achievementUnlocked() {
        // 连续三次轻触
        DispatchQueue.main.async {
            self.lightImpact()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.mediumImpact()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.success()
                }
            }
        }
    }
    
    /// 复发记录反馈（温和的提醒）
    func relapseRecorded() {
        softImpact()
    }
    
    /// 计时器重置反馈
    func timerReset() {
        mediumImpact()
    }
    
    /// 呼吸训练节奏反馈
    func breathingRhythm() {
        softImpact()
    }
}
