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
    
    @State private var selectedSegment: HomeSegment = .home
    @State private var showRelapseSheet = false
    @State private var showMotivationCard = false
    @State private var showNewEntrySheet = false
    @State private var selectedEntry: JournalEntry?
    @State private var relapseTimeRange: TimeRange = .month
    @State private var recordsTab: RecordsTab = .journal
    @State private var unreadNotificationCount: Int = 1
    @State private var currentTime = Date()
    
    // 定时器更新
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.backgroundDark.ignoresSafeArea()
                
                VStack(spacing: 10) {
                    Group {
                        switch selectedSegment {
                        case .home:
                            homeContent
                        case .records:
                            recordsTabContent
                        }
                    }
                }
                .animation(.easeInOut(duration: 0.25), value: selectedSegment)
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    segmentPicker
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    notificationButton
                }
            }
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

    // MARK: - Segments

    private enum HomeSegment: String, CaseIterable {
        case home
        case records
        
        var title: String {
            switch self {
            case .home:
                return "首页"
            case .records:
                return "记录"
            }
        }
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
    
    private var segmentPicker: some View {
        Picker("首页切换", selection: $selectedSegment) {
            ForEach(HomeSegment.allCases, id: \.self) { segment in
                Text(segment.title)
                    .tag(segment)
            }
        }
        .pickerStyle(.segmented)
        .controlSize(.small)
    }
    
    private var notificationButton: some View {
        NavigationLink(destination: NotificationsView()) {
            ZStack(alignment: .topTrailing) {
                Image(systemName: "bell")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.textPrimary)
                
                if unreadNotificationCount > 0 {
                    Circle()
                        .fill(Color.error)
                        .frame(width: 9, height: 9)
                        .overlay(
                            Circle()
                                .stroke(Color.backgroundDark, lineWidth: 1.5)
                        )
                        .offset(x: 6, y: -5)
                }
            }
        }
        .buttonStyle(.plain)
    }
    
    private var homeContent: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 20) {
                // 主计时器卡片
                TimerCard(
                    startDate: appState.startDate,
                    currentTime: currentTime,
                    themeColor: appState.themeColor.color
                )
                .padding(.horizontal)

                OverviewSummaryRow(
                    currentStreak: appState.currentStreak,
                    bestStreak: appState.bestStreak,
                    themeColor: appState.themeColor.color
                )
                .padding(.horizontal)
                
                // 快捷操作按钮
                HStack(spacing: 16) {
                    // 我复发了按钮
                    Button(action: { showRelapseSheet = true }) {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                            Text("我复发了")
                        }
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.warning)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(Color.warning.opacity(0.15))
                        .clipShape(Capsule())
                    }
                    
                    // 需要帮助按钮
                    NavigationLink(destination: ToolboxView()) {
                        HStack {
                            Image(systemName: "lifepreserver.fill")
                            Text("需要帮助")
                        }
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.primaryCyan)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(Color.primaryCyan.opacity(0.15))
                        .clipShape(Capsule())
                    }
                }
                .padding(.horizontal)
                
                // 成长树
                GrowthTreeCard(days: appState.currentStreak)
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
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(color.opacity(0.22), lineWidth: 1)
                )
        )
        .shadow(color: Color.black.opacity(0.12), radius: 10, x: 0, y: 6)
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
    
    private var timeInterval: TimeInterval {
        currentTime.timeIntervalSince(startDate)
    }
    
    private var days: Int { timeInterval.days }
    private var hours: Int { timeInterval.hours }
    private var minutes: Int { timeInterval.minutes }
    private var seconds: Int { timeInterval.seconds }
    
    private var growthLevel: GrowthTreeLevel {
        GrowthTreeLevel.level(for: days)
    }
    
    private var nextGrowthLevel: GrowthTreeLevel? {
        growthLevel.nextLevel
    }
    
    private var ringProgress: Double {
        guard let next = nextGrowthLevel else { return 1.0 }
        let span = max(1, next.minDays - growthLevel.minDays)
        let value = Double(days - growthLevel.minDays) / Double(span)
        return min(max(value, 0), 1)
    }
    
    private var daysToNext: Int? {
        nextGrowthLevel.map { max(0, $0.minDays - days) }
    }
    
    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Label("坚持计时", systemImage: "flame.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(themeColor)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(
                        Capsule()
                            .fill(themeColor.opacity(0.16))
                    )
                
                Spacer()
                
                Text(growthLevel.name)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.textPrimary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(Color.backgroundSecondary.opacity(0.9))
                    )
            }
            
            dayRing
            
            HStack(spacing: 12) {
                TimeUnitView(value: hours, unit: "时", accent: themeColor)
                TimeUnitView(value: minutes, unit: "分", accent: themeColor)
                TimeUnitView(value: seconds, unit: "秒", accent: themeColor)
            }
            
            HStack(spacing: 8) {
                Label("开始于 \(startDate.fullDateString)", systemImage: "calendar")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
                
                Spacer()
                
                if let next = nextGrowthLevel, let remaining = daysToNext {
                    Text("距 \(next.name) \(remaining) 天")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(themeColor)
                }
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(timerBackground)
        .shadow(color: themeColor.opacity(0.12), radius: 22, x: 0, y: 12)
    }
    
    private var daysGradient: LinearGradient {
        LinearGradient(
            colors: [
                themeColor,
                Color.primaryCyan.opacity(0.9)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    private var ringGradient: AngularGradient {
        AngularGradient(
            colors: [
                themeColor.opacity(0.35),
                themeColor,
                Color.primaryGreen
            ],
            center: .center
        )
    }
    
    private var dayRing: some View {
        ZStack {
            Circle()
                .stroke(themeColor.opacity(0.12), lineWidth: 18)
            
            Circle()
                .trim(from: 0, to: ringProgress)
                .stroke(
                    ringGradient,
                    style: StrokeStyle(lineWidth: 14, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: themeColor.opacity(0.35), radius: 10, x: 0, y: 6)
            
            Circle()
                .stroke(Color.white.opacity(0.06), lineWidth: 1)
            
            VStack(spacing: 4) {
                Text("\(days)")
                    .font(.system(size: 84, weight: .bold, design: .rounded))
                    .foregroundStyle(daysGradient)
                    .shadow(color: themeColor.opacity(0.25), radius: 10, x: 0, y: 6)
                
                Text("坚持天数")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.textSecondary)
            }
        }
        .frame(width: 210, height: 210)
        .padding(.vertical, 2)
    }
    
    private var timerBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 30)
                .fill(Color.backgroundCard)
            
            RoundedRectangle(cornerRadius: 30)
                .fill(
                    LinearGradient(
                        colors: [
                            themeColor.opacity(0.18),
                            Color.backgroundSecondary.opacity(0.82)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            RoundedRectangle(cornerRadius: 30)
                .stroke(themeColor.opacity(0.28), lineWidth: 1)
            
            RoundedRectangle(cornerRadius: 30)
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
                .blendMode(.overlay)
            
            Circle()
                .fill(themeColor.opacity(0.26))
                .frame(width: 220, height: 220)
                .blur(radius: 80)
                .offset(x: 140, y: -160)
            
            Circle()
                .fill(themeColor.opacity(0.12))
                .frame(width: 240, height: 240)
                .blur(radius: 100)
                .offset(x: -160, y: 200)
        }
    }
}

struct TimeUnitView: View {
    let value: Int
    let unit: String
    let accent: Color
    
    var body: some View {
        VStack(spacing: 6) {
            Text(String(format: "%02d", value))
                .font(.system(size: 26, weight: .bold, design: .monospaced))
                .foregroundColor(.textPrimary)
            
            Text(unit)
                .font(.caption2.weight(.semibold))
                .foregroundColor(.textSecondary)
            
            Circle()
                .fill(accent.opacity(0.7))
                .frame(width: 5, height: 5)
                .padding(.top, 2)
        }
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.backgroundSecondary.opacity(0.92))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(accent.opacity(0.26), lineWidth: 1)
                )
        )
        .shadow(color: accent.opacity(0.12), radius: 8, x: 0, y: 6)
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
        VStack(spacing: 18) {
            headerRow
            treeOrb
            
            if let nextLevel = level.nextLevel, let remaining = daysToNext {
                progressPanel(nextLevel: nextLevel, remaining: remaining)
            } else {
                maxLevelPanel
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity)
        .background(treeBackground)
        .shadow(color: Color.primaryCyan.opacity(0.12), radius: 16, x: 0, y: 10)
    }
    
    private var headerRow: some View {
        HStack(spacing: 10) {
            Label("成长树", systemImage: "leaf.fill")
                .font(.headline)
                .foregroundColor(.textPrimary)
            
            Spacer()
            
            Text(level.name)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.primaryCyan)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(Color.primaryCyan.opacity(0.14))
                )
        }
    }
    
    private var treeOrb: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color.primaryCyan.opacity(0.28),
                            Color.backgroundSecondary.opacity(0.9)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Circle()
                .stroke(Color.primaryCyan.opacity(0.35), lineWidth: 1)
            
            Circle()
                .fill(Color.primaryCyan.opacity(0.22))
                .frame(width: 110, height: 110)
                .blur(radius: 24)
            
            VStack(spacing: 6) {
                Text(level.emoji)
                    .font(.system(size: 74))
                
                Text("第 \(days) 天")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.textSecondary)
            }
        }
        .frame(width: 170, height: 170)
        .padding(.vertical, 4)
    }
    
    private func progressPanel(nextLevel: GrowthTreeLevel, remaining: Int) -> some View {
        VStack(spacing: 10) {
            progressBar
            
            HStack {
                Text("距离 \(nextLevel.name)")
                    .font(.caption)
                    .foregroundColor(.textMuted)
                
                Spacer()
                
                Text("还需 \(remaining) 天")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.textPrimary)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.backgroundSecondary.opacity(0.9))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.primaryCyan.opacity(0.18), lineWidth: 1)
                )
        )
    }
    
    private var maxLevelPanel: some View {
        HStack(spacing: 8) {
            Image(systemName: "sparkles")
                .foregroundColor(.gold)
            
            Text("🎉 已达到最高等级！")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.gold)
        }
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.gold.opacity(0.12))
        )
    }
    
    private var progressBar: some View {
        GeometryReader { geometry in
            let width = geometry.size.width * progress
            
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.backgroundDark.opacity(0.12))
                
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [Color.primaryCyan, Color.primaryGreen],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: max(width, 12))
            }
        }
        .frame(height: 12)
    }
    
    private var treeBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 22)
                .fill(Color.backgroundCard)
            
            RoundedRectangle(cornerRadius: 22)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.primaryCyan.opacity(0.12),
                            Color.backgroundSecondary.opacity(0.7)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            RoundedRectangle(cornerRadius: 22)
                .stroke(Color.primaryCyan.opacity(0.2), lineWidth: 1)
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
            ZStack(alignment: .topTrailing) {
                Circle()
                    .fill(Color.primaryCyan.opacity(0.18))
                    .frame(width: 140, height: 140)
                    .blur(radius: 24)
                    .offset(x: 60, y: -60)
                
                Circle()
                    .fill(Color.primaryAmber.opacity(0.16))
                    .frame(width: 120, height: 120)
                    .blur(radius: 28)
                    .offset(x: 80, y: -40)
                
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(Color.primaryCyan.opacity(0.18))
                                .frame(width: 42, height: 42)
                            
                            Image(systemName: "sparkles")
                                .font(.headline)
                                .foregroundColor(.primaryCyan)
                        }
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("每日激励")
                                .font(.headline)
                                .foregroundColor(.textPrimary)
                            
                            Text(card.category.rawValue)
                                .font(.caption)
                                .foregroundColor(.textSecondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.textMuted)
                    }
                    
                    Text(card.title)
                        .font(.title3.weight(.bold))
                        .foregroundColor(.textPrimary)
                    
                    Text(card.content)
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)
                        .lineLimit(3)
                    
                    HStack(spacing: 8) {
                        Text("查看完整卡片")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.primaryCyan)
                        
                        Image(systemName: "arrow.right.circle.fill")
                            .foregroundColor(.primaryCyan)
                    }
                    .padding(.top, 2)
                }
                .padding(22)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 22))
        }
        .buttonStyle(ScaleButtonStyle())
    }
    
    private var cardBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 22)
                .fill(Color.backgroundCard)
            
            RoundedRectangle(cornerRadius: 22)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.primaryCyan.opacity(0.12),
                            Color.backgroundSecondary.opacity(0.72)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            RoundedRectangle(cornerRadius: 22)
                .stroke(Color.primaryCyan.opacity(0.22), lineWidth: 1)
        }
        .shadow(color: Color.primaryCyan.opacity(0.12), radius: 16, x: 0, y: 10)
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
