//
//  AppState.swift
//  ReSelf
//
//  全局应用状态管理
//

import SwiftUI
import Combine

enum AppTab: String, Hashable {
    case home
    case achievements
    case toolbox
    case profile
}

class AppState: ObservableObject {
    enum AppMode: Equatable {
        case standard
        case records
    }

    // MARK: - Published Properties
    
    /// 当前连续天数
    @Published var currentStreak: Int = 0
    
    /// 历史最佳记录
    @Published var bestStreak: Int = 0
    
    /// 开始日期
    @Published var startDate: Date = Date()
    

    /// 当前应用模式（标准 / 记录）
    @Published var appMode: AppMode = .standard

    /// 当前选中的主 Tab
    @Published var selectedTab: AppTab = .home

    // MARK: - Notification State

    /// 未读消息数量（用于首页红点）
    @Published var unreadNotificationCount: Int = 2
    
    // MARK: - Initialization
    
    init() {
        // 从 UserDefaults 加载设置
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

    /// 将所有通知标记为已读
    func markNotificationsAsRead() {
        unreadNotificationCount = 0
    }

    /// 同步未读数量（例如从通知列表计算）
    func syncUnreadNotificationCount(_ count: Int) {
        unreadNotificationCount = max(0, count)
    }
    
    /// 重置计时器（复发后）
    func resetStreak() {
        startDate = Date()
        UserDefaults.standard.set(startDate, forKey: "streakStartDate")
        updateCurrentStreak()
    }

    /// 手动设置开始日期（用于测试）
    func setStartDate(_ date: Date) {
        startDate = date
        UserDefaults.standard.set(startDate, forKey: "streakStartDate")
        updateCurrentStreak()
    }
    
}
