//
//  RelapseView.swift
//  ReSelf
//
//  复发记录与分析视图
//

import SwiftUI
import SwiftData
import Charts

struct RelapseView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Relapse.date, order: .reverse) private var relapses: [Relapse]
    
    @State private var selectedTimeRange: TimeRange = .month
    @State private var showRecordSheet = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.backgroundDark.ignoresSafeArea()
                VStack(spacing: 0) {
                    relapseTopBar
                    relapseContent
                }
            }
            .overlay(alignment: .bottomTrailing) {
                relapseAddButton
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .navigationBar)
        }
        .sheet(isPresented: $showRecordSheet) {
            RelapseRecordSheet(isPresented: $showRecordSheet) { relapse in
                modelContext.insert(relapse)
                appState.resetStreak()
                let descriptor = FetchDescriptor<Relapse>()
                if let items = try? modelContext.fetch(descriptor) {
                    _ = AchievementService.updateAfterRelapse(
                        relapseCount: items.count,
                        currentStreak: appState.currentStreak,
                        in: modelContext
                    )
                }
            }
        }
    }

    private var relapseContent: some View {
        ScrollView {
            VStack(spacing: 24) {
                // 统计概览
                StatisticsOverviewCard(relapses: filteredRelapses)
                    .padding(.horizontal)
                
                // 趋势图表
                TrendChartCard(relapses: filteredRelapses, timeRange: selectedTimeRange)
                    .padding(.horizontal)
                
                // 触发因素分析
                TriggerAnalysisCard(relapses: filteredRelapses)
                    .padding(.horizontal)
                
                // 情绪分析
                EmotionAnalysisCard(relapses: filteredRelapses)
                    .padding(.horizontal)
                
                // 时段分布
                TimeDistributionCard(relapses: filteredRelapses)
                    .padding(.horizontal)
                
                // 历史记录列表
                RelapseHistoryCard(relapses: filteredRelapses)
                    .padding(.horizontal)
                
                Spacer(minLength: 100)
            }
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize, axes: .vertical)
    }

    private var relapseTopBar: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                Text("复发分析")
                    .font(.headline.weight(.semibold))
                    .foregroundColor(.textPrimary)
                
                Spacer(minLength: 0)
            }
            
            timeRangePicker
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 10)
        .safeAreaPadding(.top, 8)
        .background(
            Color.backgroundDark
                .ignoresSafeArea(edges: .top)
        )
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.adaptive(light: "000000", dark: "FFFFFF").opacity(0.06))
                .frame(height: 1)
                .padding(.horizontal, 16)
        }
    }

    private var timeRangePicker: some View {
        Picker("时间范围", selection: $selectedTimeRange) {
            ForEach(TimeRange.allCases, id: \.self) { range in
                Text(range.title).tag(range)
            }
        }
        .pickerStyle(.segmented)
    }

    private var filteredRelapses: [Relapse] {
        let startDate: Date
        switch selectedTimeRange {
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
    
    private var relapseAddButton: some View {
        Button(action: { showRecordSheet = true }) {
            Image(systemName: "plus")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.inkDark)
                .frame(width: 56, height: 56)
                .background(
                    Circle()
                        .fill(Color.primaryCyan)
                )
                .shadow(color: Color.black.opacity(0.2), radius: 12, x: 0, y: 8)
        }
        .buttonStyle(.plain)
        .padding(.trailing, 20)
        .padding(.bottom, 24)
        .accessibilityLabel("记录复发")
    }
}

// MARK: - Time Range

enum TimeRange: String, CaseIterable {
    case week, month, year, all
    
    var title: String {
        switch self {
        case .week: return "本周"
        case .month: return "本月"
        case .year: return "本年"
        case .all: return "全部"
        }
    }
}

// MARK: - Statistics Overview Card

struct StatisticsOverviewCard: View {
    let relapses: [Relapse]
    
    private var totalCount: Int { relapses.count }
    
    private var averageRegret: Double {
        guard !relapses.isEmpty else { return 0 }
        return Double(relapses.reduce(0) { $0 + $1.regretLevel }) / Double(relapses.count)
    }
    
    private var averageStreakBefore: Double {
        guard !relapses.isEmpty else { return 0 }
        return Double(relapses.reduce(0) { $0 + $1.streakDays }) / Double(relapses.count)
    }
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("统计概览")
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                Spacer()
            }
            
            HStack(spacing: 16) {
                OverviewStatItem(
                    title: "复发次数",
                    value: "\(totalCount)",
                    icon: "arrow.counterclockwise",
                    color: .warning
                )
                
                OverviewStatItem(
                    title: "平均后悔指数",
                    value: String(format: "%.1f", averageRegret),
                    icon: "heart.slash.fill",
                    color: .error
                )
                
                OverviewStatItem(
                    title: "平均坚持天数",
                    value: String(format: "%.1f", averageStreakBefore),
                    icon: "calendar",
                    color: .primaryCyan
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

struct OverviewStatItem: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            
            Text(value)
                .font(.title2.weight(.bold))
                .foregroundColor(.textPrimary)
            
            Text(title)
                .font(.caption2)
                .foregroundColor(.textMuted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Trend Chart Card

struct TrendChartCard: View {
    let relapses: [Relapse]
    let timeRange: TimeRange
    
    private var chartData: [(date: Date, count: Int)] {
        let calendar = Calendar.current
        var data: [Date: Int] = [:]
        
        // 根据时间范围确定分组粒度
        for relapse in relapses {
            let key: Date
            switch timeRange {
            case .week:
                key = calendar.startOfDay(for: relapse.date)
            case .month:
                key = calendar.startOfDay(for: relapse.date)
            case .year, .all:
                let components = calendar.dateComponents([.year, .month], from: relapse.date)
                key = calendar.date(from: components)!
            }
            data[key, default: 0] += 1
        }
        
        return data.map { (date: $0.key, count: $0.value) }
            .sorted { $0.date < $1.date }
    }
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("复发趋势")
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                Spacer()
            }
            
            if chartData.isEmpty {
                Text("暂无数据")
                    .font(.subheadline)
                    .foregroundColor(.textMuted)
                    .frame(height: 150)
            } else {
                Chart(chartData, id: \.date) { item in
                    BarMark(
                        x: .value("日期", item.date),
                        y: .value("次数", item.count)
                    )
                    .foregroundStyle(Color.warning.gradient)
                    .cornerRadius(4)
                }
                .chartXAxis {
                    AxisMarks(values: .automatic) { _ in
                        AxisGridLine()
                        AxisValueLabel()
                    }
                }
                .chartYAxis {
                    AxisMarks(values: .automatic) { _ in
                        AxisGridLine()
                        AxisValueLabel()
                    }
                }
                .frame(height: 150)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.backgroundCard)
        )
    }
}

// MARK: - Trigger Analysis Card

struct TriggerAnalysisCard: View {
    let relapses: [Relapse]
    
    private var triggerCounts: [(trigger: String, count: Int)] {
        var counts: [String: Int] = [:]
        for relapse in relapses {
            for trigger in relapse.triggers {
                counts[trigger, default: 0] += 1
            }
        }
        return counts.map { (trigger: $0.key, count: $0.value) }
            .sorted { $0.count > $1.count }
            .prefix(5)
            .map { $0 }
    }
    
    private var maxCount: Int {
        triggerCounts.first?.count ?? 1
    }
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("触发因素分析")
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                Spacer()
            }
            
            if triggerCounts.isEmpty {
                Text("暂无数据")
                    .font(.subheadline)
                    .foregroundColor(.textMuted)
            } else {
                VStack(spacing: 12) {
                    ForEach(triggerCounts, id: \.trigger) { item in
                        HStack {
                            Text(item.trigger)
                                .font(.subheadline)
                                .foregroundColor(.textPrimary)
                                .frame(width: 80, alignment: .leading)
                            
                            GeometryReader { geometry in
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.warning.opacity(0.3))
                                    .frame(width: geometry.size.width * CGFloat(item.count) / CGFloat(maxCount))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(Color.warning)
                                            .frame(width: geometry.size.width * CGFloat(item.count) / CGFloat(maxCount))
                                    )
                            }
                            .frame(height: 20)
                            
                            Text("\(item.count)")
                                .font(.caption)
                                .foregroundColor(.textMuted)
                                .frame(width: 30, alignment: .trailing)
                        }
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.backgroundCard)
        )
    }
}

// MARK: - Emotion Analysis Card

struct EmotionAnalysisCard: View {
    let relapses: [Relapse]
    
    private var emotionCounts: [(emotion: String, count: Int, emoji: String)] {
        var counts: [String: Int] = [:]
        for relapse in relapses {
            for emotion in relapse.emotions {
                counts[emotion, default: 0] += 1
            }
        }
        return counts.map { emotion, count in
            let emoji = EmotionType(rawValue: emotion)?.emoji ?? "😐"
            return (emotion: emotion, count: count, emoji: emoji)
        }
        .sorted { $0.count > $1.count }
        .prefix(5)
        .map { $0 }
    }
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("情绪分析")
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                Spacer()
            }
            
            if emotionCounts.isEmpty {
                Text("暂无数据")
                    .font(.subheadline)
                    .foregroundColor(.textMuted)
            } else {
                HStack(spacing: 12) {
                    ForEach(emotionCounts, id: \.emotion) { item in
                        VStack(spacing: 8) {
                            Text(item.emoji)
                                .font(.title)
                            
                            Text(item.emotion)
                                .font(.caption)
                                .foregroundColor(.textSecondary)
                            
                            Text("\(item.count)")
                                .font(.caption.weight(.bold))
                                .foregroundColor(.textPrimary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.backgroundCard)
        )
    }
}

// MARK: - Time Distribution Card

struct TimeDistributionCard: View {
    let relapses: [Relapse]
    
    private var hourDistribution: [(hour: Int, count: Int)] {
        var counts: [Int: Int] = [:]
        for relapse in relapses {
            let hour = relapse.time.hour
            counts[hour, default: 0] += 1
        }
        return (0..<24).map { hour in
            (hour: hour, count: counts[hour] ?? 0)
        }
    }
    
    private var peakHour: Int? {
        hourDistribution.max(by: { $0.count < $1.count })?.hour
    }
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("时段分布")
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                Spacer()
                
                if let peak = peakHour, hourDistribution[peak].count > 0 {
                    Text("高峰: \(peak):00")
                        .font(.caption)
                        .foregroundColor(.warning)
                }
            }
            
            if relapses.isEmpty {
                Text("暂无数据")
                    .font(.subheadline)
                    .foregroundColor(.textMuted)
            } else {
                Chart(hourDistribution, id: \.hour) { item in
                    BarMark(
                        x: .value("小时", item.hour),
                        y: .value("次数", item.count)
                    )
                    .foregroundStyle(
                        item.hour == peakHour ? Color.warning : Color.primaryCyan.opacity(0.6)
                    )
                }
                .chartXAxis {
                    AxisMarks(values: [0, 6, 12, 18, 23]) { value in
                        AxisValueLabel {
                            if let hour = value.as(Int.self) {
                                Text("\(hour)")
                            }
                        }
                    }
                }
                .frame(height: 100)
            }
            
            // 时段说明
            HStack(spacing: 20) {
                TimeRangeLabel(range: "凌晨", hours: "0-6")
                TimeRangeLabel(range: "上午", hours: "6-12")
                TimeRangeLabel(range: "下午", hours: "12-18")
                TimeRangeLabel(range: "晚上", hours: "18-24")
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.backgroundCard)
        )
    }
}

struct TimeRangeLabel: View {
    let range: String
    let hours: String
    
    var body: some View {
        VStack(spacing: 2) {
            Text(range)
                .font(.caption2)
                .foregroundColor(.textSecondary)
            Text(hours)
                .font(.caption2)
                .foregroundColor(.textMuted)
        }
    }
}

// MARK: - Relapse History Card

struct RelapseHistoryCard: View {
    let relapses: [Relapse]
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("历史记录")
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                Spacer()
            }
            
            if relapses.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.largeTitle)
                        .foregroundColor(.success)
                    
                    Text("太棒了！没有复发记录")
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)
                }
                .padding(.vertical, 20)
            } else {
                VStack(spacing: 12) {
                    ForEach(relapses.prefix(5)) { relapse in
                        RelapseHistoryItem(relapse: relapse)
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.backgroundCard)
        )
    }
}

struct RelapseHistoryItem: View {
    let relapse: Relapse
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(relapse.date.dateTimeString)
                    .font(.subheadline)
                    .foregroundColor(.textPrimary)
                
                HStack(spacing: 8) {
                    Text("坚持了 \(relapse.streakDays) 天")
                        .font(.caption)
                        .foregroundColor(.textMuted)
                    
                    if !relapse.triggers.isEmpty {
                        Text("·")
                            .foregroundColor(.textMuted)
                        Text(relapse.triggers.first ?? "")
                            .font(.caption)
                            .foregroundColor(.warning)
                    }
                }
            }
            
            Spacer()
            
            // 后悔指数
            VStack(spacing: 2) {
                Text("\(relapse.regretLevel)")
                    .font(.title3.weight(.bold))
                    .foregroundColor(regretColor(relapse.regretLevel))
                Text("后悔")
                    .font(.caption2)
                    .foregroundColor(.textMuted)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.backgroundSecondary.opacity(0.5))
        )
    }
    
    private func regretColor(_ level: Int) -> Color {
        switch level {
        case 1...3: return .success
        case 4...6: return .warning
        case 7...10: return .error
        default: return .textMuted
        }
    }
}

// MARK: - Relapse Record Sheet

struct RelapseRecordSheet: View {
    @Binding var isPresented: Bool
    @EnvironmentObject var appState: AppState
    
    let onSave: (Relapse) -> Void
    
    @State private var selectedDate = Date()
    @State private var selectedTime = Date()
    @State private var regretLevel: Double = 5
    @State private var selectedTriggers: Set<String> = []
    @State private var selectedEmotions: Set<String> = []
    @State private var selectedLocation: String = ""
    @State private var notes: String = ""
    @State private var currentStep = 0
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.backgroundDark.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // 进度指示器
                    ProgressView(value: Double(currentStep + 1), total: 4)
                        .tint(.primaryCyan)
                        .padding()
                    
                    TabView(selection: $currentStep) {
                        // Step 1: 时间
                        TimeSelectionStep(
                            selectedDate: $selectedDate,
                            selectedTime: $selectedTime
                        )
                        .tag(0)
                        
                        // Step 2: 触发因素
                        TriggerSelectionStep(selectedTriggers: $selectedTriggers)
                            .tag(1)
                        
                        // Step 3: 情绪
                        EmotionSelectionStep(selectedEmotions: $selectedEmotions)
                            .tag(2)
                        
                        // Step 4: 后悔指数和备注
                        RegretAndNotesStep(
                            regretLevel: $regretLevel,
                            notes: $notes
                        )
                        .tag(3)
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    
                    // 底部按钮
                    HStack(spacing: 16) {
                        if currentStep > 0 {
                            Button("上一步") {
                                withAnimation {
                                    currentStep -= 1
                                }
                            }
                            .buttonStyle(.bordered)
                        }
                        
                        Spacer()
                        
                        if currentStep < 3 {
                            Button("下一步") {
                                withAnimation {
                                    currentStep += 1
                                }
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.primaryCyan)
                        } else {
                            Button("保存记录") {
                                saveRelapse()
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.primaryCyan)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("记录复发")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") {
                        isPresented = false
                    }
                }
            }
        }
    }
    
    private func saveRelapse() {
        let relapse = Relapse(
            date: selectedDate,
            time: selectedTime,
            streakDays: appState.currentStreak,
            regretLevel: Int(regretLevel),
            triggers: Array(selectedTriggers),
            emotions: Array(selectedEmotions),
            location: selectedLocation.isEmpty ? nil : selectedLocation,
            notes: notes.isEmpty ? nil : notes
        )
        
        onSave(relapse)
        isPresented = false
    }
}

// MARK: - Record Steps

struct TimeSelectionStep: View {
    @Binding var selectedDate: Date
    @Binding var selectedTime: Date
    
    var body: some View {
        VStack(spacing: 24) {
            Text("什么时候发生的？")
                .font(.title2.weight(.bold))
                .foregroundColor(.textPrimary)
            
            VStack(spacing: 16) {
                DatePicker("日期", selection: $selectedDate, displayedComponents: .date)
                    .datePickerStyle(.compact)
                
                DatePicker("时间", selection: $selectedTime, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.compact)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.backgroundCard)
            )
            
            Spacer()
        }
        .padding()
    }
}

struct TriggerSelectionStep: View {
    @Binding var selectedTriggers: Set<String>
    
    var body: some View {
        VStack(spacing: 24) {
            Text("是什么触发了这次？")
                .font(.title2.weight(.bold))
                .foregroundColor(.textPrimary)
            
            Text("选择所有相关的因素")
                .font(.subheadline)
                .foregroundColor(.textSecondary)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(TriggerType.allCases) { trigger in
                    TriggerButton(
                        trigger: trigger,
                        isSelected: selectedTriggers.contains(trigger.rawValue),
                        onTap: {
                            if selectedTriggers.contains(trigger.rawValue) {
                                selectedTriggers.remove(trigger.rawValue)
                            } else {
                                selectedTriggers.insert(trigger.rawValue)
                            }
                        }
                    )
                }
            }
            
            Spacer()
        }
        .padding()
    }
}

struct TriggerButton: View {
    let trigger: TriggerType
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                Image(systemName: trigger.icon)
                Text(trigger.rawValue)
                    .font(.subheadline)
            }
            .foregroundColor(isSelected ? .backgroundDark : .textPrimary)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.primaryCyan : Color.backgroundCard)
            )
        }
    }
}

struct EmotionSelectionStep: View {
    @Binding var selectedEmotions: Set<String>
    
    var body: some View {
        VStack(spacing: 24) {
            Text("当时的情绪状态？")
                .font(.title2.weight(.bold))
                .foregroundColor(.textPrimary)
            
            Text("选择所有相关的情绪")
                .font(.subheadline)
                .foregroundColor(.textSecondary)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(EmotionType.allCases) { emotion in
                    EmotionButton(
                        emotion: emotion,
                        isSelected: selectedEmotions.contains(emotion.rawValue),
                        onTap: {
                            if selectedEmotions.contains(emotion.rawValue) {
                                selectedEmotions.remove(emotion.rawValue)
                            } else {
                                selectedEmotions.insert(emotion.rawValue)
                            }
                        }
                    )
                }
            }
            
            Spacer()
        }
        .padding()
    }
}

struct EmotionButton: View {
    let emotion: EmotionType
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                Text(emotion.emoji)
                    .font(.title)
                Text(emotion.rawValue)
                    .font(.caption)
            }
            .foregroundColor(isSelected ? .backgroundDark : .textPrimary)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color(hex: emotion.color) : Color.backgroundCard)
            )
        }
    }
}

struct RegretAndNotesStep: View {
    @Binding var regretLevel: Double
    @Binding var notes: String
    
    var body: some View {
        VStack(spacing: 24) {
            Text("后悔程度？")
                .font(.title2.weight(.bold))
                .foregroundColor(.textPrimary)
            
            VStack(spacing: 16) {
                Text("\(Int(regretLevel))")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(regretColor)
                
                Slider(value: $regretLevel, in: 1...10, step: 1)
                    .tint(regretColor)
                
                HStack {
                    Text("1 - 没什么")
                        .font(.caption)
                        .foregroundColor(.textMuted)
                    Spacer()
                    Text("10 - 非常后悔")
                        .font(.caption)
                        .foregroundColor(.textMuted)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.backgroundCard)
            )
            
            VStack(alignment: .leading, spacing: 8) {
                Text("备注（可选）")
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)
                
                TextEditor(text: $notes)
                    .frame(height: 100)
                    .padding(8)
                    .background(Color.backgroundCard)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            
            Spacer()
        }
        .padding()
    }
    
    private var regretColor: Color {
        switch Int(regretLevel) {
        case 1...3: return .success
        case 4...6: return .warning
        case 7...10: return .error
        default: return .textMuted
        }
    }
}

#Preview {
    RelapseView()
        .environmentObject(AppState())
}
