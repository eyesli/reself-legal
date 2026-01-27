//
//  Relapse.swift
//  ReSelf
//
//  复发记录模型
//

import Foundation
import SwiftData

@Model
final class Relapse {
    var id: UUID
    var date: Date
    var time: Date
    var streakDays: Int  // 复发前的连续天数
    var regretLevel: Int  // 后悔指数 1-10
    var triggers: [String]  // 触发因素
    var emotions: [String]  // 情绪状态
    var location: String?  // 场景/地点
    var notes: String?  // 备注
    var createdAt: Date
    
    init(
        id: UUID = UUID(),
        date: Date = Date(),
        time: Date = Date(),
        streakDays: Int = 0,
        regretLevel: Int = 5,
        triggers: [String] = [],
        emotions: [String] = [],
        location: String? = nil,
        notes: String? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.date = date
        self.time = time
        self.streakDays = streakDays
        self.regretLevel = regretLevel
        self.triggers = triggers
        self.emotions = emotions
        self.location = location
        self.notes = notes
        self.createdAt = createdAt
    }
}

// MARK: - Trigger Types

enum TriggerType: String, CaseIterable, Identifiable {
    case stress = "压力"
    case boredom = "无聊"
    case loneliness = "孤独"
    case anxiety = "焦虑"
    case insomnia = "失眠"
    case socialMedia = "社交媒体"
    case alcohol = "饮酒"
    case fatigue = "疲劳"
    case conflict = "冲突/争吵"
    case sexualContent = "偶遇敏感内容"
    case other = "其他"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .stress: return "bolt.fill"
        case .boredom: return "moon.zzz.fill"
        case .loneliness: return "person.fill.questionmark"
        case .anxiety: return "heart.slash.fill"
        case .insomnia: return "bed.double.fill"
        case .socialMedia: return "iphone"
        case .alcohol: return "wineglass.fill"
        case .fatigue: return "battery.25"
        case .conflict: return "exclamationmark.bubble.fill"
        case .sexualContent: return "eye.slash.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }
}

// MARK: - Emotion Types

enum EmotionType: String, CaseIterable, Identifiable {
    case sad = "悲伤"
    case angry = "愤怒"
    case anxious = "焦虑"
    case depressed = "沮丧"
    case lonely = "孤独"
    case bored = "无聊"
    case stressed = "压力大"
    case tired = "疲惫"
    case frustrated = "挫败"
    case hopeless = "绝望"
    case excited = "兴奋"
    case neutral = "平静"
    
    var id: String { rawValue }
    
    var emoji: String {
        switch self {
        case .sad: return "😢"
        case .angry: return "😠"
        case .anxious: return "😰"
        case .depressed: return "😞"
        case .lonely: return "🥺"
        case .bored: return "😑"
        case .stressed: return "😫"
        case .tired: return "😴"
        case .frustrated: return "😤"
        case .hopeless: return "😔"
        case .excited: return "😳"
        case .neutral: return "😐"
        }
    }
    
    var color: String {
        switch self {
        case .sad, .depressed, .hopeless: return "6C5CE7"
        case .angry, .frustrated: return "E74C3C"
        case .anxious, .stressed: return "F39C12"
        case .lonely, .bored: return "95A5A6"
        case .tired: return "3498DB"
        case .excited: return "E91E63"
        case .neutral: return "00D4AA"
        }
    }
}

// MARK: - Location Types

enum LocationType: String, CaseIterable, Identifiable {
    case bedroom = "卧室"
    case bathroom = "浴室"
    case livingRoom = "客厅"
    case office = "办公室"
    case publicPlace = "公共场所"
    case other = "其他"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .bedroom: return "bed.double.fill"
        case .bathroom: return "shower.fill"
        case .livingRoom: return "sofa.fill"
        case .office: return "desktopcomputer"
        case .publicPlace: return "building.2.fill"
        case .other: return "mappin.circle.fill"
        }
    }
}

// MARK: - Relapse Analysis

struct RelapseAnalysis {
    let totalRelapses: Int
    let averageStreakBeforeRelapse: Double
    let mostCommonTriggers: [(trigger: String, count: Int)]
    let mostCommonEmotions: [(emotion: String, count: Int)]
    let mostCommonLocations: [(location: String, count: Int)]
    let averageRegretLevel: Double
    let weeklyTrend: [Date: Int]  // 周复发趋势
    let monthlyTrend: [Date: Int]  // 月复发趋势
    let timeOfDayDistribution: [Int: Int]  // 时段分布 (0-23小时)
}
