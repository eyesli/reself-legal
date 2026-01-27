//
//  NotificationService.swift
//  ReSelf
//
//  本地通知服务
//

import Foundation
import UserNotifications

class NotificationService {
    static let shared = NotificationService()
    
    private let notificationCenter = UNUserNotificationCenter.current()
    
    private init() {}
    
    // MARK: - Permission
    
    /// 请求通知权限
    func requestPermission() async -> Bool {
        do {
            let granted = try await notificationCenter.requestAuthorization(options: [.alert, .sound, .badge])
            return granted
        } catch {
            print("通知权限请求失败: \(error.localizedDescription)")
            return false
        }
    }
    
    /// 检查通知权限状态
    func checkPermissionStatus() async -> UNAuthorizationStatus {
        let settings = await notificationCenter.notificationSettings()
        return settings.authorizationStatus
    }
    
    // MARK: - Daily Reminder
    
    /// 安排每日提醒
    func scheduleDailyReminder(at time: Date) {
        // 取消之前的每日提醒
        cancelDailyReminder()
        
        let content = UNMutableNotificationContent()
        content.title = "每日反思时间 🌟"
        content.body = "今天过得怎么样？花几分钟记录一下你的想法和感受吧。"
        content.sound = .default
        content.categoryIdentifier = "DAILY_REMINDER"
        
        // 设置触发时间
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: time)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: NotificationIdentifier.dailyReminder,
            content: content,
            trigger: trigger
        )
        
        notificationCenter.add(request) { error in
            if let error = error {
                print("安排每日提醒失败: \(error.localizedDescription)")
            }
        }
    }
    
    /// 取消每日提醒
    func cancelDailyReminder() {
        notificationCenter.removePendingNotificationRequests(withIdentifiers: [NotificationIdentifier.dailyReminder])
    }
    
    // MARK: - Milestone Notifications
    
    /// 安排里程碑通知
    func scheduleMilestoneNotification(days: Int, at date: Date) {
        let content = UNMutableNotificationContent()
        content.title = getMilestoneTitle(for: days)
        content.body = getMilestoneBody(for: days)
        content.sound = .default
        content.categoryIdentifier = "MILESTONE"
        
        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: date.timeIntervalSinceNow,
            repeats: false
        )
        
        let request = UNNotificationRequest(
            identifier: "\(NotificationIdentifier.milestone)_\(days)",
            content: content,
            trigger: trigger
        )
        
        notificationCenter.add(request) { error in
            if let error = error {
                print("安排里程碑通知失败: \(error.localizedDescription)")
            }
        }
    }
    
    private func getMilestoneTitle(for days: Int) -> String {
        switch days {
        case 1: return "🎉 第一天完成！"
        case 3: return "💪 三天达成！"
        case 7: return "🏆 一周冠军！"
        case 14: return "⭐ 两周战士！"
        case 30: return "🌟 月度英雄！"
        case 60: return "🔥 双月传奇！"
        case 90: return "👑 季度王者！"
        case 180: return "🌳 半年巨人！"
        case 365: return "🎊 年度传奇！"
        default: return "🎯 新里程碑！"
        }
    }
    
    private func getMilestoneBody(for days: Int) -> String {
        switch days {
        case 1: return "万里长征第一步，你已经迈出了最重要的一步！"
        case 3: return "三天的坚持证明了你的决心，继续保持！"
        case 7: return "整整一周！你的大脑正在重建健康的神经通路。"
        case 14: return "两周的努力，你正在成为更好的自己。"
        case 30: return "一个月！这是一个重要的转折点，你做到了！"
        case 60: return "两个月的坚持，你的意志力已经显著增强。"
        case 90: return "90天！科学证明，你的大脑已经发生了显著变化。"
        case 180: return "半年！你已经证明了自己可以掌控生活。"
        case 365: return "整整一年！你是真正的传奇，为你骄傲！"
        default: return "恭喜你达成新的里程碑！继续前进！"
        }
    }
    
    // MARK: - Encouragement Notifications
    
    /// 发送鼓励通知
    func sendEncouragementNotification() {
        let encouragements = [
            ("你很棒！💪", "每一天的坚持都是胜利，为自己骄傲吧。"),
            ("保持专注 🎯", "记住你为什么开始，你正在成为更好的自己。"),
            ("你不孤单 🤝", "无数人和你一起在这条路上前行，你并不孤单。"),
            ("相信自己 ⭐", "你已经证明了自己的力量，继续相信自己。"),
            ("今天也要加油 🌟", "新的一天，新的机会，你可以的！")
        ]
        
        let (title, body) = encouragements.randomElement()!
        
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: trigger
        )
        
        notificationCenter.add(request)
    }
    
    // MARK: - Cancel All
    
    /// 取消所有待处理的通知
    func cancelAllNotifications() {
        notificationCenter.removeAllPendingNotificationRequests()
    }
    
    /// 清除所有已发送的通知
    func clearDeliveredNotifications() {
        notificationCenter.removeAllDeliveredNotifications()
    }
}

// MARK: - Notification Identifiers

struct NotificationIdentifier {
    static let dailyReminder = "com.reself.dailyReminder"
    static let milestone = "com.reself.milestone"
    static let encouragement = "com.reself.encouragement"
}
