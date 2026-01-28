//
//  HomeView.swift
//  ReSelf
//
//  首页视图 - 计时器和统计
//

import SwiftUI
import SwiftData
import Combine

struct HomeView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \JournalEntry.date, order: .reverse) private var journalEntries: [JournalEntry]
    @Query(sort: \Relapse.date, order: .reverse) private var relapses: [Relapse]
    
    @State private var showRelapseSheet = false
    @State private var showMotivationCard = false
    @State private var showNewEntrySheet = false
    @State private var selectedEntry: JournalEntry?
    @State private var relapseTimeRange: TimeRange = .month
    @State private var recordsTab: RecordsTab = .journal
    @State private var currentTime = Date()
    
    // 定时器更新
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.backgroundDark.ignoresSafeArea()
                homeContent
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .navigationBar)
        }
        .sheet(isPresented: $showRelapseSheet) {
            RelapseRecordSheet(
                isPresented: $showRelapseSheet,
                onSave: handleRelapse
            )
        }
        .sheet(isPresented: $showMotivationCard) {
            MotivationCardSheet(isPresented: $showMotivationCard)
        }
        .sheet(isPresented: $showNewEntrySheet) {
            JournalEditorSheet(
                isPresented: $showNewEntrySheet,
                entry: nil,
                streakDay: appState.currentStreak
            )
        }
        .sheet(item: $selectedEntry) { entry in
            JournalEditorSheet(
                isPresented: .constant(true),
                entry: entry,
                streakDay: appState.currentStreak,
                onDismiss: { selectedEntry = nil }
            )
        }
        .onReceive(timer) { _ in
            currentTime = Date()
        }
    }
    
    private func handleRelapse(_ relapse: Relapse) {
        // 保存复发记录
        modelContext.insert(relapse)
        
        // 重置计时器
        appState.resetStreak()
        
        // 触觉反馈
        HapticService.shared.relapseRecorded()
    }

    private enum RecordsTab: String, CaseIterable {
        case journal
        case relapse
        
        var title: String {
            switch self {
            case .journal:
                return "日记"
            case .relapse:
                return "复发分析"
            }
        }
        
        var icon: String {
            switch self {
            case .journal:
                return "book.fill"
            case .relapse:
                return "chart.bar.fill"
            }
        }
    }
    
    private var homeContent: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 20) {
                // 主计时器卡片
                TimerCard(
                    startDate: appState.startDate,
                    currentTime: currentTime,
                    themeColor: appState.themeColor.color,
                    currentStreak: appState.currentStreak,
                    bestStreak: appState.bestStreak
                )
                .padding(.horizontal)
                
                // 快捷操作按钮
                HStack(spacing: 14) {
                    // 我复发了按钮
                    Button(action: {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                            showRelapseSheet = true
                        }
                    }) {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                            Text("我复发了")
                        }
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.inkDark)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(appState.themeColor.color.opacity(0.78))
                        .clipShape(Capsule())
                    }
                    .buttonStyle(BounceButtonStyle())
                    
                    // 需要帮助按钮
                    Button {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                            appState.appMode = .standard
                            appState.selectedTab = .toolbox
                        }
                    } label: {
                        HStack {
                            Image(systemName: "lifepreserver.fill")
                            Text("需要帮助")
                        }
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.inkDark)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(appState.themeColor.color.opacity(0.78))
                        .clipShape(Capsule())
                    }
                    .buttonStyle(BounceButtonStyle())
                }
                .padding(.horizontal)
                
                // 每日激励卡片
                DailyMotivationCard(onTap: { showMotivationCard = true })
                    .padding(.horizontal)
            }
            .padding(.top, 0)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize, axes: .vertical)
    }
    
    private var recordsTabContent: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 18) {
                recordsInlineBar
                
                switch recordsTab {
                case .journal:
                    journalSection
                case .relapse:
                    relapseSection
                }
            }
            .padding(.top, 0)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize, axes: .vertical)
    }
    
    private var recordsInlineBar: some View {
        HStack(spacing: 10) {
            recordsTabItem(.journal)
            recordsTabItem(.relapse)
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(Color.backgroundCard.opacity(0.98))
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .stroke(Color.white.opacity(0.05), lineWidth: 1)
                )
        )
        .padding(.horizontal, 16)
        .shadow(color: Color.black.opacity(0.18), radius: 14, x: 0, y: 8)
    }
    
    private func recordsTabItem(_ tab: RecordsTab) -> some View {
        let isSelected = recordsTab == tab
        let activeColor = tab == .relapse ? Color.warning : appState.themeColor.color
        let foreground = isSelected ? activeColor : Color.textSecondary
        
        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                recordsTab = tab
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: tab.icon)
                    .font(.system(size: 16, weight: .semibold))
                
                Text(tab.title)
                    .font(.caption.weight(.semibold))
            }
            .foregroundColor(foreground)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? activeColor.opacity(0.18) : Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(isSelected ? activeColor.opacity(0.28) : Color.clear, lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Journal Section
    
    private var journalSection: some View {
        VStack(spacing: 16) {
            SectionHeader(
                icon: "book.fill",
                title: "日记",
                actionTitle: "写日记",
                themeColor: appState.themeColor.color,
                action: { showNewEntrySheet = true }
            )
            
            if journalEntries.isEmpty {
                journalEmptyCard
            } else {
                if !hasTodayEntry {
                    TodayPromptCard(onTap: { showNewEntrySheet = true })
                }
                
                ForEach(journalEntries) { entry in
                    JournalEntryCard(entry: entry)
                        .onTapGesture {
                            selectedEntry = entry
                        }
                }
            }
        }
        .padding(.horizontal)
    }
    
    private var journalEmptyCard: some View {
        VStack(spacing: 16) {
            Image(systemName: "book.closed.fill")
                .font(.system(size: 42))
                .foregroundColor(.textMuted)
            
            VStack(spacing: 6) {
                Text("开始记录你的旅程")
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                
                Text("写下感受与反思，让改变被看见。")
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            Button(action: { showNewEntrySheet = true }) {
                HStack(spacing: 8) {
                    Image(systemName: "square.and.pencil")
                    Text("写第一篇日记")
                        .fontWeight(.semibold)
                }
                .foregroundColor(.inkDark)
                .padding(.horizontal, 28)
                .padding(.vertical, 12)
                .background(
                    Capsule()
                        .fill(appState.themeColor.color)
                )
            }
            .buttonStyle(.plain)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.backgroundCard)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(appState.themeColor.color.opacity(0.25), lineWidth: 1)
                )
        )
    }
    
    private var hasTodayEntry: Bool {
        journalEntries.contains { $0.date.isToday }
    }
    
    // MARK: - Relapse Section
    
    private var relapseSection: some View {
        VStack(spacing: 16) {
            SectionHeader(
                icon: "chart.bar.fill",
                title: "复发分析",
                actionTitle: "记录",
                themeColor: .warning,
                action: { showRelapseSheet = true }
            )
            
            Picker("时间范围", selection: $relapseTimeRange) {
                ForEach(TimeRange.allCases, id: \.self) { range in
                    Text(range.title).tag(range)
                }
            }
            .pickerStyle(.segmented)
            .padding(8)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.backgroundCard.opacity(0.9))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.warning.opacity(0.25), lineWidth: 1)
                    )
            )
            
            StatisticsOverviewCard(relapses: filteredRelapses)
            TrendChartCard(relapses: filteredRelapses, timeRange: relapseTimeRange)
            TriggerAnalysisCard(relapses: filteredRelapses)
            EmotionAnalysisCard(relapses: filteredRelapses)
            TimeDistributionCard(relapses: filteredRelapses)
            RelapseHistoryCard(relapses: filteredRelapses)
        }
        .padding(.horizontal)
    }
    
    private var filteredRelapses: [Relapse] {
        let startDate: Date
        switch relapseTimeRange {
        case .week:
            startDate = Date().addingDays(-7)
        case .month:
            startDate = Date().addingDays(-30)
        case .year:
            startDate = Date().addingDays(-365)
        case .all:
            return relapses
        }
        return relapses.filter { $0.date >= startDate }
    }
}

// MARK: - Overview Summary Row

private struct OverviewSummaryRow: View {
    let currentStreak: Int
    let bestStreak: Int
    let themeColor: Color
    
    var body: some View {
        HStack(spacing: 12) {
            SummaryBadge(
                icon: "flame.fill",
                title: "当前连续",
                value: "\(currentStreak) 天",
                color: themeColor
            )
            
            SummaryBadge(
                icon: "trophy.fill",
                title: "历史最佳",
                value: "\(bestStreak) 天",
                color: .gold
            )
        }
    }
}

private struct SummaryBadge: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.18))
                    .frame(width: 38, height: 38)
                
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.subheadline.weight(.semibold))
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.textMuted)
                
                Text(value)
                    .font(.headline.weight(.semibold))
                    .foregroundColor(.textPrimary)
            }
            
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.backgroundCard)
        )
        .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 6)
    }
}

// MARK: - Shared Section Header

private struct SectionHeader: View {
    let icon: String
    let title: String
    let actionTitle: String
    let themeColor: Color
    let action: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(themeColor.opacity(0.18))
                    .frame(width: 40, height: 40)
                
                Image(systemName: icon)
                    .font(.headline)
                    .foregroundColor(themeColor)
            }
            
            Text(title)
                .font(.title3.weight(.semibold))
                .foregroundColor(.textPrimary)
            
            Spacer()
            
            Button(action: action) {
                Text(actionTitle)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(themeColor)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(themeColor.opacity(0.15))
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.backgroundCard)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(themeColor.opacity(0.22), lineWidth: 1)
                )
        )
        .shadow(color: Color.black.opacity(0.14), radius: 10, x: 0, y: 6)
    }
}

// MARK: - Timer Card

struct TimerCard: View {
    let startDate: Date
    let currentTime: Date
    let themeColor: Color
    let currentStreak: Int
    let bestStreak: Int
    
    private var timeInterval: TimeInterval {
        currentTime.timeIntervalSince(startDate)
    }
    
    private var days: Int { timeInterval.days }
    private var hours: Int { timeInterval.hours }
    private var minutes: Int { timeInterval.minutes }
    private var seconds: Int { timeInterval.seconds }
    
    private var growthLevel: GrowthTreeLevel {
        GrowthTreeLevel.level(for: currentStreak)
    }
    
    private var growthProgress: Double {
        guard let nextLevel = growthLevel.nextLevel else { return 1.0 }
        let currentMin = growthLevel.minDays
        let nextMin = nextLevel.minDays
        let span = max(1, nextMin - currentMin)
        let value = Double(currentStreak - currentMin) / Double(span)
        return min(max(value, 0), 1)
    }
    
    private var daysToNextLevel: Int? {
        growthLevel.nextLevel.map { max(0, $0.minDays - currentStreak) }
    }
    
    var body: some View {
        ZStack {
            Circle()
                .fill(themeColor.opacity(0.16))
                .frame(width: 220, height: 220)
                .blur(radius: 60)
            
            Circle()
                .fill(Color.primaryGreen.opacity(0.1))
                .frame(width: 180, height: 180)
                .blur(radius: 70)
                .offset(x: 50, y: -80)
            
            VStack(spacing: 10) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(themeColor)
                        .frame(width: 6, height: 6)
                    
                    Text("SOBER TIME")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .tracking(2)
                        .foregroundColor(.textSecondary.opacity(0.85))
                }
                
                ZStack {
                    VStack(spacing: 6) {
                        Text("\(days)")
                            .font(.system(size: 96, weight: .light, design: .serif))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color.textPrimary, Color.textPrimary.opacity(0.82)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .contentTransition(.numericText())
                        
                        Text("DAYS OF GROWTH")
                            .font(.system(size: 12, weight: .medium))
                            .tracking(1)
                            .foregroundColor(.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                }
                .overlay(alignment: .topTrailing) {
                    AchievementDetail(
                        icon: "leaf.fill",
                        title: "成就阶段",
                        value: growthLevel.name,
                        subtitle: milestoneSubtitle,
                        tint: Color.primaryGreen
                    )
                    .frame(width: 140, alignment: .leading)
                    .padding(.top, 6)
                }
                
                HStack(spacing: 10) {
                    DetailTimePill(value: days, unit: "DAY")
                    DetailTimePill(value: hours, unit: "HR")
                    DetailTimePill(value: minutes, unit: "MIN")
                    DetailTimePill(value: seconds, unit: "SEC")
                }
                .padding(.top, 8)
                
                HStack(spacing: 16) {
                    AchievementInline(
                        icon: "flame.fill",
                        title: "当前连续",
                        value: "\(currentStreak)天",
                        tint: themeColor
                    )
                    
                    AchievementInline(
                        icon: "crown.fill",
                        title: "历史最佳",
                        value: "\(bestStreak)天",
                        tint: Color.primaryAmber
                    )
                }
                .padding(.top, 8)
                
                Text("开始于 \(startDate.fullDateString)")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
                    .padding(.top, 6)
            }
            .padding(.vertical, 36)
            .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 6)
        .background(
            RoundedRectangle(cornerRadius: 32)
                .fill(Color.backgroundCard.opacity(0.88))
                .shadow(color: Color.black.opacity(0.05), radius: 26, x: 0, y: 12)
        )
        .overlay(alignment: .topLeading) {
            ZStack {
                Circle()
                    .fill(Color.warning.opacity(0.18))
                    .frame(width: 28, height: 28)
                
                Image(systemName: "flame.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.warning)
            }
            .padding(.leading, 24)
            .padding(.top, 22)
        }
    }

    private var milestoneSubtitle: String? {
        guard let next = growthLevel.nextLevel, let remaining = daysToNextLevel else {
            return "已达到最高等级"
        }
        return "距\(next.name) \(remaining)天"
    }
}

private struct DetailTimePill: View {
    let value: Int
    let unit: String
    
    var body: some View {
        HStack(spacing: 6) {
            Text("\(value)")
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundColor(.textPrimary)
            
            Text(unit)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(.textSecondary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(Color.backgroundSecondary)
        )
    }
}

private struct AchievementInline: View {
    let icon: String
    let title: String
    let value: String
    let tint: Color
    
    var body: some View {
        HStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(tint.opacity(0.16))
                    .frame(width: 22, height: 22)
                
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(tint)
            }
            
            Text(title)
                .font(.caption2)
                .foregroundColor(.textMuted)
            
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.textPrimary)
        }
    }
}

private struct AchievementDetail: View {
    let icon: String
    let title: String
    let value: String
    let subtitle: String?
    let tint: Color
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            ZStack {
                Circle()
                    .fill(tint.opacity(0.16))
                    .frame(width: 22, height: 22)
                
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(tint)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption2)
                    .foregroundColor(.textMuted)
                
                Text(value)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.textPrimary)
                
                if let subtitle {
                    Text(subtitle)
                        .font(.caption2)
                        .foregroundColor(.textSecondary)
                }
            }
        }
    }
}

// MARK: - Growth Tree Card

struct GrowthTreeCard: View {
    let days: Int
    
    private var level: GrowthTreeLevel {
        GrowthTreeLevel.level(for: days)
    }
    
    private var progress: Double {
        guard let nextLevel = level.nextLevel else { return 1.0 }
        let currentMin = level.minDays
        let nextMin = nextLevel.minDays
        let span = max(1, nextMin - currentMin)
        let value = Double(days - currentMin) / Double(span)
        return min(max(value, 0), 1)
    }
    
    private var daysToNext: Int? {
        level.nextLevel.map { max(0, $0.minDays - days) }
    }
    
    var body: some View {
        HStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(Color.primaryGreen.opacity(0.12))
                    .frame(width: 68, height: 68)
                
                Image(systemName: "tree.fill")
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(LinearGradient.etherealGradient)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text(level.name)
                    .font(.title3.weight(.medium))
                    .foregroundColor(.textPrimary)
                
                if let next = level.nextLevel, let remaining = daysToNext {
                    Text("距离 \(next.name) 还需 \(remaining) 天")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                    
                    progressBar
                        .frame(height: 6)
                        .padding(.top, 2)
                } else {
                    Text("已达到最高等级")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.primaryAmber)
                }
            }
            
            Spacer(minLength: 0)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.backgroundCard)
                .shadow(color: Color.black.opacity(0.045), radius: 20, x: 0, y: 10)
        )
    }
    
    private var progressBar: some View {
        GeometryReader { geo in
            let fillWidth = max(geo.size.width * progress, 8)
            
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.backgroundSecondary)
                
                Capsule()
                    .fill(LinearGradient.etherealGradient)
                    .frame(width: fillWidth)
            }
        }
    }
}

// MARK: - Statistics Card

struct StatisticsCard: View {
    let currentStreak: Int
    let bestStreak: Int
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("统计数据")
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                
                Spacer()
            }
            
            HStack(spacing: 20) {
                StatItem(
                    title: "当前连续",
                    value: "\(currentStreak)",
                    unit: "天",
                    icon: "flame.fill",
                    color: .primaryCyan
                )
                
                StatItem(
                    title: "历史最佳",
                    value: "\(bestStreak)",
                    unit: "天",
                    icon: "trophy.fill",
                    color: .gold
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.backgroundCard)
        )
    }
}

struct StatItem: View {
    let title: String
    let value: String
    let unit: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(.textPrimary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.textMuted)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.1))
        )
    }
}

// MARK: - Daily Motivation Card

struct DailyMotivationCard: View {
    let onTap: () -> Void
    
    @State private var card = MotivationCard.randomCard()
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Image(systemName: "quote.opening")
                        .font(.title2)
                        .foregroundColor(.primaryAmber)
                    
                    Spacer()
                    
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.textSecondary)
                }
                
                Text(card.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.textSecondary)
                
                Text(card.content)
                    .font(.system(size: 18, weight: .light))
                    .lineSpacing(6)
                    .foregroundColor(.textPrimary)
                    .multilineTextAlignment(.leading)
                
                Text("# \(card.category.rawValue)")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.primaryAmber)
                    .padding(.top, 2)
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.backgroundCard)
                    .shadow(color: Color.black.opacity(0.04), radius: 20, x: 0, y: 10)
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Motivation Card Sheet

struct MotivationCardSheet: View {
    @Binding var isPresented: Bool
    @State private var cards = MotivationCard.defaultCards.shuffled()
    @State private var currentIndex = 0
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.backgroundDark.ignoresSafeArea()
                
                VStack(spacing: 24) {
                    // 卡片
                    TabView(selection: $currentIndex) {
                        ForEach(Array(cards.enumerated()), id: \.element.id) { index, card in
                            MotivationCardView(card: card)
                                .tag(index)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .automatic))
                    .frame(height: 300)
                    
                    // 提示
                    Text("左右滑动查看更多")
                        .font(.caption)
                        .foregroundColor(.textMuted)
                }
                .padding()
            }
            .navigationTitle("激励卡片")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") {
                        isPresented = false
                    }
                }
            }
        }
    }
}

struct MotivationCardView: View {
    let card: MotivationCard
    
    var body: some View {
        VStack(spacing: 20) {
            Text(card.category.rawValue)
                .font(.caption)
                .foregroundColor(.primaryCyan)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(Color.primaryCyan.opacity(0.15))
                .clipShape(Capsule())
            
            Text(card.title)
                .font(.title2.weight(.bold))
                .foregroundColor(.textPrimary)
                .multilineTextAlignment(.center)
            
            Text(card.content)
                .font(.body)
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(6)
        }
        .padding(32)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.backgroundCard)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.primaryCyan.opacity(0.3), lineWidth: 1)
                )
        )
        .padding(.horizontal)
    }
}

#Preview {
    HomeView()
        .environmentObject(AppState())
}
