//
//  JournalEntry.swift
//  ReSelf
//
//  日记条目模型
//

import Foundation
import SwiftData

@Model
final class JournalEntry {
    var id: UUID
    var date: Date
    var content: String
    var mood: String  // EmotionType.rawValue
    var gratitude: String?  // 感恩的事
    var challenge: String?  // 今日挑战
    var victory: String?  // 今日胜利
    var streakDay: Int  // 记录时的连续天数
    var isPrivate: Bool  // 是否为私密日记
    var createdAt: Date
    var updatedAt: Date
    
    init(
        id: UUID = UUID(),
        date: Date = Date(),
        content: String = "",
        mood: String = EmotionType.neutral.rawValue,
        gratitude: String? = nil,
        challenge: String? = nil,
        victory: String? = nil,
        streakDay: Int = 0,
        isPrivate: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.date = date
        self.content = content
        self.mood = mood
        self.gratitude = gratitude
        self.challenge = challenge
        self.victory = victory
        self.streakDay = streakDay
        self.isPrivate = isPrivate
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    /// 更新日记
    func update(content: String? = nil, mood: String? = nil, gratitude: String? = nil, challenge: String? = nil, victory: String? = nil) {
        if let content = content { self.content = content }
        if let mood = mood { self.mood = mood }
        if let gratitude = gratitude { self.gratitude = gratitude }
        if let challenge = challenge { self.challenge = challenge }
        if let victory = victory { self.victory = victory }
        self.updatedAt = Date()
    }
    
    /// 获取日期的格式化字符串
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年M月d日 EEEE"
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: date)
    }
    
    /// 获取心情表情
    var moodEmoji: String {
        EmotionType(rawValue: mood)?.emoji ?? "😐"
    }
    
    /// 模糊化内容（隐私展示）
    var blurredContent: String {
        guard content.count > 10 else { return "••••••••••" }
        let prefix = String(content.prefix(5))
        return prefix + "••••••••••"
    }
}

// MARK: - Journal Prompts

struct JournalPrompt {
    let id: String
    let question: String
    let category: PromptCategory
    
    enum PromptCategory: String, CaseIterable {
        case reflection = "反思"
        case gratitude = "感恩"
        case challenge = "挑战"
        case growth = "成长"
        case emotion = "情绪"
    }
}

extension JournalPrompt {
    static let defaultPrompts: [JournalPrompt] = [
        // 反思类
        JournalPrompt(id: "r1", question: "今天我做得最好的一件事是什么？", category: .reflection),
        JournalPrompt(id: "r2", question: "如果今天可以重来，我会做什么不同的选择？", category: .reflection),
        JournalPrompt(id: "r3", question: "今天有什么让我感到骄傲的时刻？", category: .reflection),
        
        // 感恩类
        JournalPrompt(id: "g1", question: "今天我最感激的三件事是什么？", category: .gratitude),
        JournalPrompt(id: "g2", question: "今天谁帮助了我？我如何表达感谢？", category: .gratitude),
        JournalPrompt(id: "g3", question: "今天有什么小确幸让我微笑？", category: .gratitude),
        
        // 挑战类
        JournalPrompt(id: "c1", question: "今天我面对的最大挑战是什么？我是如何应对的？", category: .challenge),
        JournalPrompt(id: "c2", question: "有什么诱惑我成功抵抗了？", category: .challenge),
        JournalPrompt(id: "c3", question: "明天我可能会面对什么挑战？我该如何准备？", category: .challenge),
        
        // 成长类
        JournalPrompt(id: "gr1", question: "今天我学到了什么新东西？", category: .growth),
        JournalPrompt(id: "gr2", question: "我正在成为什么样的人？", category: .growth),
        JournalPrompt(id: "gr3", question: "一年后的我会如何看待今天的自己？", category: .growth),
        
        // 情绪类
        JournalPrompt(id: "e1", question: "今天我的整体心情如何？是什么影响了它？", category: .emotion),
        JournalPrompt(id: "e2", question: "今天有什么情绪我没有表达出来？", category: .emotion),
        JournalPrompt(id: "e3", question: "我现在最需要什么来让自己感觉更好？", category: .emotion),
    ]
    
    static func randomPrompt() -> JournalPrompt {
        defaultPrompts.randomElement() ?? defaultPrompts[0]
    }
    
    static func prompts(for category: PromptCategory) -> [JournalPrompt] {
        defaultPrompts.filter { $0.category == category }
    }
}
