//
//  AppState.swift
//  ReSelf
//
//  全局应用状态管理
//

import SwiftUI
import Combine

class AppState: ObservableObject {
    // MARK: - Published Properties
    
    /// 当前连续天数
    @Published var currentStreak: Int = 0
    
    /// 历史最佳记录
    @Published var bestStreak: Int = 0
    
    /// 开始日期
    @Published var startDate: Date = Date()
    
    /// 是否启用生物识别
    @Published var isBiometricEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isBiometricEnabled, forKey: "isBiometricEnabled")
        }
    }
    
    /// 应用图标样式
    @Published var appIconStyle: AppIconStyle {
        didSet {
            UserDefaults.standard.set(appIconStyle.rawValue, forKey: "appIconStyle")
            updateAppIcon()
        }
    }
    
    /// 每日提醒时间
    @Published var dailyReminderTime: Date {
        didSet {
            UserDefaults.standard.set(dailyReminderTime, forKey: "dailyReminderTime")
            scheduleDailyReminder()
        }
    }
    
    /// 是否启用每日提醒
    @Published var isDailyReminderEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isDailyReminderEnabled, forKey: "isDailyReminderEnabled")
            if isDailyReminderEnabled {
                scheduleDailyReminder()
            } else {
                cancelDailyReminder()
            }
        }
    }
    
    /// 主题颜色
    @Published var themeColor: ThemeColor {
        didSet {
            UserDefaults.standard.set(themeColor.rawValue, forKey: "themeColor")
        }
    }
    
    // MARK: - Initialization
    
    init() {
        // 从 UserDefaults 加载设置
        self.isBiometricEnabled = UserDefaults.standard.bool(forKey: "isBiometricEnabled")
        
        let iconRawValue = UserDefaults.standard.string(forKey: "appIconStyle") ?? AppIconStyle.default.rawValue
        self.appIconStyle = AppIconStyle(rawValue: iconRawValue) ?? .default
        
        self.dailyReminderTime = UserDefaults.standard.object(forKey: "dailyReminderTime") as? Date ?? Calendar.current.date(bySettingHour: 21, minute: 0, second: 0, of: Date())!
        
        self.isDailyReminderEnabled = UserDefaults.standard.bool(forKey: "isDailyReminderEnabled")
        
        let themeRawValue = UserDefaults.standard.string(forKey: "themeColor") ?? ThemeColor.cyan.rawValue
        self.themeColor = ThemeColor(rawValue: themeRawValue) ?? .cyan
        
        // 加载开始日期
        if let savedStartDate = UserDefaults.standard.object(forKey: "streakStartDate") as? Date {
            self.startDate = savedStartDate
        } else {
            self.startDate = Date()
            UserDefaults.standard.set(startDate, forKey: "streakStartDate")
        }
        
        // 加载最佳记录
        self.bestStreak = UserDefaults.standard.integer(forKey: "bestStreak")
        
        // 计算当前连续天数
        updateCurrentStreak()
    }
    
    // MARK: - Methods
    
    /// 更新当前连续天数
    func updateCurrentStreak() {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: startDate, to: Date())
        currentStreak = max(0, components.day ?? 0)
        
        // 更新最佳记录
        if currentStreak > bestStreak {
            bestStreak = currentStreak
            UserDefaults.standard.set(bestStreak, forKey: "bestStreak")
        }
    }
    
    /// 重置计时器（复发后）
    func resetStreak() {
        startDate = Date()
        UserDefaults.standard.set(startDate, forKey: "streakStartDate")
        updateCurrentStreak()
    }
    
    /// 更新应用图标
    private func updateAppIcon() {
        guard UIApplication.shared.supportsAlternateIcons else { return }
        
        let iconName: String? = appIconStyle == .default ? nil : appIconStyle.rawValue
        
        UIApplication.shared.setAlternateIconName(iconName) { error in
            if let error = error {
                print("更换图标失败: \(error.localizedDescription)")
            }
        }
    }
    
    /// 安排每日提醒
    private func scheduleDailyReminder() {
        NotificationService.shared.scheduleDailyReminder(at: dailyReminderTime)
    }
    
    /// 取消每日提醒
    private func cancelDailyReminder() {
        NotificationService.shared.cancelDailyReminder()
    }
}

// MARK: - Enums

enum AppIconStyle: String, CaseIterable {
    case `default` = "AppIcon"
    case calendar = "CalendarIcon"
    case notes = "NotesIcon"
    case health = "HealthIcon"
    
    var displayName: String {
        switch self {
        case .default: return "默认图标"
        case .calendar: return "日历"
        case .notes: return "备忘录"
        case .health: return "健康"
        }
    }
    
    var iconPreview: String {
        switch self {
        case .default: return "leaf.fill"
        case .calendar: return "calendar"
        case .notes: return "note.text"
        case .health: return "heart.fill"
        }
    }
}

enum ThemeColor: String, CaseIterable {
    case cyan = "cyan"
    case green = "green"
    case purple = "purple"
    case orange = "orange"
    case blue = "blue"
    
    var color: Color {
        switch self {
        case .cyan: return Color.adaptive(light: "7BCB4D", dark: "9FE870")
        case .green: return Color.adaptive(light: "5FB533", dark: "7BCB4D")
        case .purple: return Color.adaptive(light: "7C5CFA", dark: "A78BFA")
        case .orange: return Color.adaptive(light: "F59E0B", dark: "FFB54D")
        case .blue: return Color.adaptive(light: "2563EB", dark: "60A5FA")
        }
    }
    
    var displayName: String {
        switch self {
        case .cyan: return "极光青"
        case .green: return "森林绿"
        case .purple: return "梦幻紫"
        case .orange: return "活力橙"
        case .blue: return "天空蓝"
        }
    }
}
