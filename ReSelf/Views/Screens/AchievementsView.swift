//
//  AchievementsView.swift
//  ReSelf
//
//  成就系统视图
//

import SwiftUI
import SwiftData

struct AchievementsView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @Query private var achievements: [Achievement]
    @Query(sort: \JournalEntry.date, order: .reverse) private var journalEntries: [JournalEntry]
    @Query(sort: \Relapse.date, order: .reverse) private var relapses: [Relapse]
    
    @State private var selectedCategory: AchievementCategory = .milestone
    @State private var showUnlockAnimation = false
    @State private var unlockedAchievement: AchievementType?
    
    var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 16) {
                    // 成长树展示
                    GrowthTreeDisplay(days: appState.currentStreak)
                        .padding(.horizontal)
                    
                    // 成就统计
                    AchievementStatsCard(
                        unlockedCount: unlockedCount,
                        totalCount: totalCount
                    )
                    .padding(.horizontal)
                    
                    // 分类选择
                    Picker("类别", selection: $selectedCategory) {
                        ForEach(AchievementCategory.allCases, id: \.self) { category in
                            Text(category.title).tag(category)
                        }
                    }
                    .pickerStyle(.segmented)
                    .controlSize(.small)
                    .padding(.horizontal)
                    
                    // 成就列表
                    LazyVStack(spacing: 10) {
                        ForEach(filteredAchievements, id: \.rawValue) { type in
                            AchievementCard(
                                type: type,
                                isUnlocked: isUnlocked(type),
                                progress: progress(for: type),
                                currentDays: appState.currentStreak
                            )
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.top, 8)
                .padding(.bottom, 8)
            }
            .safeAreaPadding(.top, 8)
            .scrollBounceBehavior(.basedOnSize, axes: .vertical)
            .background(Color.backgroundDark)
            .navigationTitle("成就")
        }
        .onAppear {
            checkAndUnlockAchievements()
        }
        .overlay {
            if showUnlockAnimation, let achievement = unlockedAchievement {
                AchievementUnlockOverlay(
                    achievement: achievement,
                    isPresented: $showUnlockAnimation
                )
            }
        }
    }
    
    private var unlockedCount: Int {
        achievements.filter { $0.isUnlocked }.count
    }
    
    private var totalCount: Int {
        AchievementType.allCases.count
    }
    
    private var filteredAchievements: [AchievementType] {
        switch selectedCategory {
        case .milestone:
            return AchievementType.milestoneAchievements
        case .behavior:
            return AchievementType.behaviorAchievements
        }
    }
    
    private func isUnlocked(_ type: AchievementType) -> Bool {
        achievements.first { $0.type == type.rawValue }?.isUnlocked ?? false
    }
    
    private func progress(for type: AchievementType) -> Double {
        if let requiredDays = type.requiredDays {
            return min(1.0, Double(appState.currentStreak) / Double(requiredDays))
        }
        return achievements.first { $0.type == type.rawValue }?.progress ?? 0
    }
    
    private func checkAndUnlockAchievements() {
        var newlyUnlocked: [AchievementType] = []
        // 检查时间里程碑成就
        for type in AchievementType.milestoneAchievements {
            if let requiredDays = type.requiredDays,
               appState.currentStreak >= requiredDays,
               !isUnlocked(type) {
                if unlockAchievement(type) {
                    newlyUnlocked.append(type)
                }
            }
        }

        // 行为成就
        let behaviorUnlocked = AchievementService.updateBehaviorAchievements(
            entries: journalEntries,
            relapses: relapses,
            currentStreak: appState.currentStreak,
            in: modelContext
        )
        newlyUnlocked.append(contentsOf: behaviorUnlocked)

        if let first = newlyUnlocked.first {
            unlockedAchievement = first
            showUnlockAnimation = true
            HapticService.shared.achievementUnlocked()
        }
    }
    
    private func unlockAchievement(_ type: AchievementType) -> Bool {
        // 查找或创建成就记录
        if let existing = achievements.first(where: { $0.type == type.rawValue }) {
            let wasUnlocked = existing.isUnlocked
            existing.unlock()
            return !wasUnlocked
        } else {
            let achievement = Achievement(type: type.rawValue)
            achievement.unlock()
            modelContext.insert(achievement)
            return true
        }
    }
}

// MARK: - Achievement Category

enum AchievementCategory: String, CaseIterable {
    case milestone = "时间里程碑"
    case behavior = "行为成就"
    
    var title: String { rawValue }
}

// MARK: - Growth Tree Display

struct GrowthTreeDisplay: View {
    let days: Int
    
    private var level: GrowthTreeLevel {
        GrowthTreeLevel.level(for: days)
    }
    
    var body: some View {
        VStack(spacing: 20) {
            // 树的动画展示
            ZStack {
                // 背景光晕
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.primaryCyan.opacity(0.3), Color.clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 100
                        )
                    )
                    .frame(width: 200, height: 200)
                
                // 树
                Text(level.emoji)
                    .font(.system(size: 100))
            }
            
            // 等级信息
            VStack(spacing: 8) {
                Text(level.name)
                    .font(.title2.weight(.bold))
                    .foregroundColor(.textPrimary)
                
                Text("第 \(days) 天")
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)
                
                // 下一等级进度
                if let nextLevel = level.nextLevel {
                    VStack(spacing: 4) {
                        ProgressView(value: progressToNextLevel)
                            .tint(.primaryCyan)
                            .frame(width: 200)
                        
                        Text("距离 \(nextLevel.name) 还需 \(nextLevel.minDays - days) 天")
                            .font(.caption)
                            .foregroundColor(.textMuted)
                    }
                    .padding(.top, 8)
                }
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.backgroundCard)
        )
    }
    
    private var progressToNextLevel: Double {
        guard let nextLevel = level.nextLevel else { return 1.0 }
        let currentMin = level.minDays
        let nextMin = nextLevel.minDays
        let value = Double(days - currentMin) / Double(nextMin - currentMin)
        return min(1.0, max(0.02, value))
    }
}

// MARK: - Achievement Stats Card

struct AchievementStatsCard: View {
    let unlockedCount: Int
    let totalCount: Int
    
    private var progress: Double {
        Double(unlockedCount) / Double(totalCount)
    }
    
    var body: some View {
        HStack(spacing: 20) {
            // 进度环
            ZStack {
                Circle()
                    .stroke(Color.backgroundSecondary, lineWidth: 8)
                    .frame(width: 60, height: 60)
                
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        LinearGradient.primaryGradient,
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .frame(width: 60, height: 60)
                    .rotationEffect(.degrees(-90))
                
                Text("\(Int(progress * 100))%")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.textPrimary)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("成就进度")
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                
                Text("已解锁 \(unlockedCount) / \(totalCount) 个成就")
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)
            }
            
            Spacer()
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.backgroundCard)
        )
    }
}

// MARK: - Achievement Card

struct AchievementCard: View {
    let type: AchievementType
    let isUnlocked: Bool
    let progress: Double
    let currentDays: Int
    
    var body: some View {
        HStack(spacing: 16) {
            // 图标
            ZStack {
                Circle()
                    .fill(isUnlocked ? type.color.opacity(0.2) : Color.backgroundSecondary)
                    .frame(width: 56, height: 56)
                
                if isUnlocked {
                    Image(systemName: type.icon)
                        .font(.title2)
                        .foregroundColor(type.color)
                } else {
                    Image(systemName: "lock.fill")
                        .font(.title3)
                        .foregroundColor(.textMuted)
                }
            }
            
            // 信息
            VStack(alignment: .leading, spacing: 4) {
                Text(type.title)
                    .font(.headline)
                    .foregroundColor(isUnlocked ? .textPrimary : .textSecondary)
                
                Text(type.description)
                    .font(.caption)
                    .foregroundColor(.textMuted)
                
                // 进度条（未解锁时显示，0 天也保留一点进度）
                if !isUnlocked {
                    ProgressView(value: max(progress, 0.02))
                        .tint(type.color)
                        .frame(maxWidth: 150)
                }
            }
            
            Spacer()
            
            // 状态
            if isUnlocked {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(.success)
            } else if let requiredDays = type.requiredDays {
                Text("\(currentDays)/\(requiredDays)")
                    .font(.caption.weight(.medium))
                    .foregroundColor(.textMuted)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.backgroundCard)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(isUnlocked ? type.color.opacity(0.3) : Color.clear, lineWidth: 1)
                )
        )
        .opacity(isUnlocked ? 1 : 0.7)
    }
}

// MARK: - Achievement Unlock Overlay

struct AchievementUnlockOverlay: View {
    let achievement: AchievementType
    @Binding var isPresented: Bool
    
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    
    var body: some View {
        ZStack {
            // 背景遮罩
            Color.black.opacity(0.7)
                .ignoresSafeArea()
                .onTapGesture {
                    dismiss()
                }
            
            // 成就卡片
            VStack(spacing: 24) {
                // 图标
                ZStack {
                    // 光晕效果
                    ForEach(0..<3) { i in
                        Circle()
                            .stroke(achievement.color.opacity(0.3 - Double(i) * 0.1), lineWidth: 2)
                            .frame(width: 120 + CGFloat(i) * 30, height: 120 + CGFloat(i) * 30)
                    }
                    
                    Circle()
                        .fill(achievement.color.opacity(0.2))
                        .frame(width: 100, height: 100)
                    
                    Image(systemName: achievement.icon)
                        .font(.system(size: 50))
                        .foregroundColor(achievement.color)
                }
                
                // 文字
                VStack(spacing: 8) {
                    Text("🎉 成就解锁！")
                        .font(.title3.weight(.medium))
                        .foregroundColor(.textSecondary)
                    
                    Text(achievement.title)
                        .font(.title.weight(.bold))
                        .foregroundColor(.textPrimary)
                    
                    Text(achievement.description)
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)
                }
                
                // 关闭按钮
                Button(action: dismiss) {
                    Text("太棒了！")
                        .font(.headline)
                        .foregroundColor(.inkDark)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 14)
                        .background(
                            Capsule()
                                .fill(LinearGradient.primaryGradient)
                        )
                }
            }
            .padding(40)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.backgroundCard)
            )
            .scaleEffect(scale)
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                scale = 1.0
                opacity = 1.0
            }
        }
    }
    
    private func dismiss() {
        withAnimation(.easeOut(duration: 0.2)) {
            scale = 0.8
            opacity = 0
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            isPresented = false
        }
    }
}

#Preview {
    AchievementsView()
        .environmentObject(AppState())
}
