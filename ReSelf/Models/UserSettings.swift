//
//  UserSettings.swift
//  ReSelf
//
//  用户设置模型
//

import Foundation
import SwiftData

@Model
final class UserSettings {
    var id: UUID
    var username: String?
    var goal: String?  // 用户的目标/动机
    var whyImportant: String?  // 为什么这很重要
    var idealLife: String?  // 理想的生活是什么样
    var createdAt: Date
    var updatedAt: Date
    
    init(
        id: UUID = UUID(),
        username: String? = nil,
        goal: String? = nil,
        whyImportant: String? = nil,
        idealLife: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.username = username
        self.goal = goal
        self.whyImportant = whyImportant
        self.idealLife = idealLife
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

// MARK: - Motivation Cards

struct MotivationCard: Identifiable {
    let id: String
    let title: String
    let content: String
    let category: MotivationCategory
    
    enum MotivationCategory: String, CaseIterable {
        case personal = "个人目标"
        case health = "身心健康"
        case relationship = "人际关系"
        case career = "事业发展"
        case wisdom = "智慧名言"
    }
}

extension MotivationCard {
    static let defaultCards: [MotivationCard] = [
        // 个人目标
        MotivationCard(id: "p1", title: "你想要的生活", content: "闭上眼睛，想象一年后的自己。你希望那时的自己是什么样子？", category: .personal),
        MotivationCard(id: "p2", title: "为什么开始", content: "回想一下你决定改变的那一刻。是什么让你下定决心？", category: .personal),
        MotivationCard(id: "p3", title: "未来的你", content: "未来的你正在看着现在的你，他会为你今天的选择感到骄傲吗？", category: .personal),
        
        // 身心健康
        MotivationCard(id: "h1", title: "大脑在恢复", content: "每一天的坚持，你的大脑都在重建健康的神经通路。科学证明，90天后会有显著改善。", category: .health),
        MotivationCard(id: "h2", title: "能量回归", content: "你会发现自己有更多的精力、更清晰的思维、更好的睡眠。", category: .health),
        MotivationCard(id: "h3", title: "自信重建", content: "每一次成功抵抗诱惑，都是在告诉自己：我可以掌控自己的生活。", category: .health),
        
        // 人际关系
        MotivationCard(id: "r1", title: "真实的连接", content: "当你不再被虚假的满足感束缚，你会更渴望真实的人际连接。", category: .relationship),
        MotivationCard(id: "r2", title: "更好的伴侣", content: "你正在成为一个更值得被爱的人，一个能够给予真诚爱的人。", category: .relationship),
        MotivationCard(id: "r3", title: "家人的期望", content: "想想那些爱你的人，他们希望看到最好版本的你。", category: .relationship),
        
        // 事业发展
        MotivationCard(id: "c1", title: "专注力提升", content: "摆脱这个习惯后，你的专注力和创造力会显著提升。", category: .career),
        MotivationCard(id: "c2", title: "时间回归", content: "想想你曾经浪费在这上面的时间，现在这些时间可以用来追求真正重要的事。", category: .career),
        MotivationCard(id: "c3", title: "成为榜样", content: "你的自律会影响周围的人，成为他们的榜样。", category: .career),
        
        // 智慧名言
        MotivationCard(id: "w1", title: "每一天都是新的开始", content: "\"不管你昨天做了什么，今天你都可以选择成为更好的自己。\"", category: .wisdom),
        MotivationCard(id: "w2", title: "进步而非完美", content: "\"追求进步，而不是完美。每一小步都是胜利。\"", category: .wisdom),
        MotivationCard(id: "w3", title: "你比你想象的更强大", content: "\"你已经战胜了无数次想要放弃的时刻，你比你想象的更强大。\"", category: .wisdom),
        MotivationCard(id: "w4", title: "当下的力量", content: "\"你无法改变过去，但你可以决定下一秒做什么。\"", category: .wisdom),
        MotivationCard(id: "w5", title: "失败是成功之母", content: "\"每一次跌倒都是学习的机会，重要的是你选择重新站起来。\"", category: .wisdom),
    ]
    
    static func randomCard() -> MotivationCard {
        defaultCards.randomElement() ?? defaultCards[0]
    }

    static func dailyCard(for date: Date = Date()) -> MotivationCard {
        guard !defaultCards.isEmpty else { return MotivationCard(id: "fallback", title: "", content: "", category: .personal) }
        let startOfDay = Calendar.current.startOfDay(for: date)
        let days = Int(startOfDay.timeIntervalSince1970 / 86_400)
        let index = abs(days) % defaultCards.count
        return defaultCards[index]
    }
    
    static func cards(for category: MotivationCategory) -> [MotivationCard] {
        defaultCards.filter { $0.category == category }
    }
}
