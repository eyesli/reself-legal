//
//  Achievement.swift
//  ReSelf
//
//  成就模型
//

import Foundation
import SwiftData
import SwiftUI

@Model
final class Achievement {
    var id: UUID
    var type: String  // AchievementType.rawValue
    var unlockedAt: Date?
    var isUnlocked: Bool
    var progress: Double  // 0.0 - 1.0
    
    init(
        id: UUID = UUID(),
        type: String,
        unlockedAt: Date? = nil,
        isUnlocked: Bool = false,
        progress: Double = 0.0
    ) {
        self.id = id
        self.type = type
        self.unlockedAt = unlockedAt
        self.isUnlocked = isUnlocked
        self.progress = progress
    }
    
    /// 解锁成就
    func unlock() {
        self.isUnlocked = true
        self.unlockedAt = Date()
        self.progress = 1.0
    }
    
    /// 更新进度
    func updateProgress(_ newProgress: Double) {
        self.progress = min(1.0, max(0.0, newProgress))
        if progress >= 1.0 && !isUnlocked {
            unlock()
        }
    }
}

// MARK: - Achievement Types

enum AchievementType: String, CaseIterable, Identifiable {
    // 时间里程碑
    case day1 = "first_day"
    case day3 = "three_days"
    case day7 = "one_week"
    case day14 = "two_weeks"
    case day30 = "one_month"
    case day60 = "two_months"
    case day90 = "three_months"
    case day180 = "six_months"
    case day365 = "one_year"
    
    // 行为成就
    case firstJournal = "first_journal"
    case journalStreak7 = "journal_streak_7"
    case journalStreak30 = "journal_streak_30"
    case usedToolbox = "used_toolbox"
    case breathingMaster = "breathing_master"
    case honestRecorder = "honest_recorder"
    case comebackKing = "comeback_king"
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .day1: return "第一步"
        case .day3: return "三日坚持者"
        case .day7: return "周冠军"
        case .day14: return "两周战士"
        case .day30: return "月度英雄"
        case .day60: return "双月传奇"
        case .day90: return "季度王者"
        case .day180: return "半年巨人"
        case .day365: return "年度传奇"
        case .firstJournal: return "初次记录"
        case .journalStreak7: return "周记达人"
        case .journalStreak30: return "月记大师"
        case .usedToolbox: return "工具使用者"
        case .breathingMaster: return "呼吸大师"
        case .honestRecorder: return "诚实记录者"
        case .comebackKing: return "王者归来"
        }
    }
    
    var description: String {
        switch self {
        case .day1: return "成功坚持 1 天"
        case .day3: return "成功坚持 3 天"
        case .day7: return "成功坚持 7 天"
        case .day14: return "成功坚持 14 天"
        case .day30: return "成功坚持 30 天"
        case .day60: return "成功坚持 60 天"
        case .day90: return "成功坚持 90 天"
        case .day180: return "成功坚持 180 天"
        case .day365: return "成功坚持 365 天"
        case .firstJournal: return "写下第一篇日记"
        case .journalStreak7: return "连续 7 天写日记"
        case .journalStreak30: return "连续 30 天写日记"
        case .usedToolbox: return "首次使用工具箱"
        case .breathingMaster: return "完成 10 次呼吸训练"
        case .honestRecorder: return "诚实记录 5 次复发"
        case .comebackKing: return "复发后重新坚持 30 天"
        }
    }
    
    var icon: String {
        switch self {
        case .day1: return "1.circle.fill"
        case .day3: return "3.circle.fill"
        case .day7: return "7.circle.fill"
        case .day14: return "14.circle.fill"
        case .day30: return "30.circle.fill"
        case .day60: return "60.circle.fill"
        case .day90: return "90.circle.fill"
        case .day180: return "180.circle.fill"
        case .day365: return "crown.fill"
        case .firstJournal: return "pencil.circle.fill"
        case .journalStreak7: return "book.fill"
        case .journalStreak30: return "books.vertical.fill"
        case .usedToolbox: return "briefcase.fill"
        case .breathingMaster: return "wind"
        case .honestRecorder: return "checkmark.seal.fill"
        case .comebackKing: return "arrow.counterclockwise.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .day1, .day3: return Color(hex: "95A5A6")  // 灰色
        case .day7, .day14: return Color(hex: "3498DB")  // 蓝色
        case .day30, .day60: return Color(hex: "00D4AA")  // 青色
        case .day90, .day180: return Color(hex: "F39C12")  // 金色
        case .day365: return Color(hex: "E74C3C")  // 红色（传奇）
        case .firstJournal, .journalStreak7, .journalStreak30: return Color(hex: "9B59B6")  // 紫色
        case .usedToolbox, .breathingMaster: return Color(hex: "1ABC9C")  // 绿色
        case .honestRecorder, .comebackKing: return Color(hex: "E91E63")  // 粉色
        }
    }
    
    var requiredDays: Int? {
        switch self {
        case .day1: return 1
        case .day3: return 3
        case .day7: return 7
        case .day14: return 14
        case .day30: return 30
        case .day60: return 60
        case .day90: return 90
        case .day180: return 180
        case .day365: return 365
        default: return nil
        }
    }
    
    /// 时间里程碑成就
    static var milestoneAchievements: [AchievementType] {
        [.day1, .day3, .day7, .day14, .day30, .day60, .day90, .day180, .day365]
    }
    
    /// 行为成就
    static var behaviorAchievements: [AchievementType] {
        [.firstJournal, .journalStreak7, .journalStreak30, .usedToolbox, .breathingMaster, .honestRecorder, .comebackKing]
    }
}

// MARK: - Growth Tree Level

enum GrowthTreeLevel: Int, CaseIterable {
    case seed = 0       // 种子 (0天)
    case sprout = 1     // 发芽 (1-3天)
    case seedling = 2   // 幼苗 (4-7天)
    case sapling = 3    // 小树 (8-14天)
    case youngTree = 4  // 年轻的树 (15-30天)
    case tree = 5       // 成熟的树 (31-60天)
    case bigTree = 6    // 大树 (61-90天)
    case ancientTree = 7 // 古树 (91天+)
    
    var name: String {
        switch self {
        case .seed: return "种子"
        case .sprout: return "发芽"
        case .seedling: return "幼苗"
        case .sapling: return "小树苗"
        case .youngTree: return "年轻的树"
        case .tree: return "成熟的树"
        case .bigTree: return "参天大树"
        case .ancientTree: return "生命之树"
        }
    }
    
    var emoji: String {
        switch self {
        case .seed: return "🌰"
        case .sprout: return "🌱"
        case .seedling: return "🌿"
        case .sapling: return "🪴"
        case .youngTree: return "🌳"
        case .tree: return "🌲"
        case .bigTree: return "🎄"
        case .ancientTree: return "🌴"
        }
    }
    
    var minDays: Int {
        switch self {
        case .seed: return 0
        case .sprout: return 1
        case .seedling: return 4
        case .sapling: return 8
        case .youngTree: return 15
        case .tree: return 31
        case .bigTree: return 61
        case .ancientTree: return 91
        }
    }
    
    static func level(for days: Int) -> GrowthTreeLevel {
        for level in GrowthTreeLevel.allCases.reversed() {
            if days >= level.minDays {
                return level
            }
        }
        return .seed
    }
    
    var nextLevel: GrowthTreeLevel? {
        let allCases = GrowthTreeLevel.allCases
        guard let currentIndex = allCases.firstIndex(of: self),
              currentIndex < allCases.count - 1 else {
            return nil
        }
        return allCases[currentIndex + 1]
    }
}
