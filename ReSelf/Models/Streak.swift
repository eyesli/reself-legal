//
//  Streak.swift
//  ReSelf
//
//  连续天数记录模型
//

import Foundation
import SwiftData

@Model
final class Streak {
    var id: UUID
    var startDate: Date
    var endDate: Date?
    var days: Int
    var isActive: Bool
    var createdAt: Date
    
    init(
        id: UUID = UUID(),
        startDate: Date = Date(),
        endDate: Date? = nil,
        days: Int = 0,
        isActive: Bool = true,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.startDate = startDate
        self.endDate = endDate
        self.days = days
        self.isActive = isActive
        self.createdAt = createdAt
    }
    
    /// 计算当前持续天数
    var currentDays: Int {
        let calendar = Calendar.current
        let end = endDate ?? Date()
        let components = calendar.dateComponents([.day], from: startDate, to: end)
        return max(0, components.day ?? 0)
    }
    
    /// 计算持续小时数
    var currentHours: Int {
        let calendar = Calendar.current
        let end = endDate ?? Date()
        let components = calendar.dateComponents([.hour], from: startDate, to: end)
        return (components.hour ?? 0) % 24
    }
    
    /// 计算持续分钟数
    var currentMinutes: Int {
        let calendar = Calendar.current
        let end = endDate ?? Date()
        let components = calendar.dateComponents([.minute], from: startDate, to: end)
        return (components.minute ?? 0) % 60
    }
    
    /// 结束当前记录
    func end() {
        self.endDate = Date()
        self.isActive = false
        self.days = currentDays
    }
}

// MARK: - Streak Statistics

struct StreakStatistics {
    let totalDays: Int
    let bestStreak: Int
    let averageStreak: Double
    let totalRelapses: Int
    let currentStreak: Int
    
    /// 本周统计
    let weeklyDays: Int
    
    /// 本月统计
    let monthlyDays: Int
    
    /// 本年统计
    let yearlyDays: Int
}
