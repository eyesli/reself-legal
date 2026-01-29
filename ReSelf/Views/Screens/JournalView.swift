//
//  JournalView.swift
//  ReSelf
//
//  日记系统视图
//

import SwiftUI
import SwiftData

struct JournalView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \JournalEntry.date, order: .reverse) private var entries: [JournalEntry]
    
    @State private var showNewEntrySheet = false
    @State private var selectedEntry: JournalEntry?
    @State private var searchText = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.backgroundDark.ignoresSafeArea()
                
                if entries.isEmpty {
                    EmptyJournalView(onCreateEntry: { showNewEntrySheet = true })
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            // 今日提示
                            TodayPromptCard(onTap: { showNewEntrySheet = true })
                                    .padding(.horizontal)
                            
                            // 日记列表
                            ForEach(filteredEntries) { entry in
                                JournalEntryCard(entry: entry)
                                    .padding(.horizontal)
                                    .onTapGesture {
                                        selectedEntry = entry
                                    }
                            }
                            
                            Spacer(minLength: 100)
                        }
                        // .padding(.top, 2)
                    }
                }
            }
            .overlay(alignment: .bottomTrailing) {
                floatingAddButton
            }
            .navigationTitle("日记")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "搜索日记")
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
    }
    
    private var hasTodayEntry: Bool {
        entries.contains { $0.date.isToday }
    }
    
    private var filteredEntries: [JournalEntry] {
        if searchText.isEmpty {
            return entries
        }
        return entries.filter { entry in
            entry.content.localizedCaseInsensitiveContains(searchText) ||
            entry.gratitude?.localizedCaseInsensitiveContains(searchText) == true ||
            entry.challenge?.localizedCaseInsensitiveContains(searchText) == true ||
            entry.victory?.localizedCaseInsensitiveContains(searchText) == true
        }
    }
    
    private var floatingAddButton: some View {
        Button(action: { showNewEntrySheet = true }) {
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
        .accessibilityLabel("新日记")
    }
}

// MARK: - Empty Journal View

struct EmptyJournalView: View {
    let onCreateEntry: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "book.closed.fill")
                .font(.system(size: 60))
                .foregroundColor(.textMuted)
            
            VStack(spacing: 8) {
                Text("开始记录你的旅程")
                    .font(.title2.weight(.bold))
                    .foregroundColor(.textPrimary)
                
                Text("日记可以帮助你反思、成长，并追踪你的进步。")
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            Button(action: onCreateEntry) {
                HStack {
                    Image(systemName: "plus")
                    Text("写第一篇日记")
                }
                .font(.headline)
                .foregroundColor(.inkDark)
                .padding(.horizontal, 32)
                .padding(.vertical, 14)
                .background(
                    Capsule()
                        .fill(LinearGradient.primaryGradient)
                )
            }
        }
        .padding()
    }
}

// MARK: - Today Prompt Card

struct TodayPromptCard: View {
    let onTap: () -> Void
    
    @State private var prompt = JournalPrompt.randomPrompt()
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "sun.max.fill")
                        .foregroundColor(.warning)
                    
                    Text("今日反思")
                        .font(.headline)
                        .foregroundColor(.textPrimary)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .foregroundColor(.textMuted)
                }
                
                Text(prompt.question)
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.leading)
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.backgroundCard)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.warning.opacity(0.3), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Journal Entry Card

struct JournalEntryCard: View {
    let entry: JournalEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 头部
            HStack {
                // 日期
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.date.shortDateString)
                        .font(.headline)
                        .foregroundColor(.textPrimary)
                    
                    Text(entry.date.weekdayName)
                        .font(.caption)
                        .foregroundColor(.textMuted)
                }
                
                Spacer()
                
                // 心情
                Text(entry.moodEmoji)
                    .font(.title)
                
                // 天数标签
                Text("第 \(entry.streakDay) 天")
                    .font(.caption)
                    .foregroundColor(.primaryCyan)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.primaryCyan.opacity(0.15))
                    .clipShape(Capsule())
            }
            
            // 内容预览
            if entry.isPrivate {
                HStack {
                    Image(systemName: "lock.fill")
                        .font(.caption)
                    Text("私密日记")
                        .font(.subheadline)
                }
                .foregroundColor(.textMuted)
            } else {
                Text(entry.content)
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)
                    .lineLimit(3)
            }
            
            // 标签
            if entry.gratitude != nil || entry.challenge != nil || entry.victory != nil {
                HStack(spacing: 8) {
                    if entry.gratitude != nil {
                        JournalTag(text: "感恩", color: .gold)
                    }
                    if entry.challenge != nil {
                        JournalTag(text: "挑战", color: .warning)
                    }
                    if entry.victory != nil {
                        JournalTag(text: "胜利", color: .success)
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

struct JournalTag: View {
    let text: String
    let color: Color
    
    var body: some View {
        Text(text)
            .font(.caption2)
            .foregroundColor(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.15))
            .clipShape(Capsule())
    }
}

// MARK: - Journal Editor Sheet

struct JournalEditorSheet: View {
    @Binding var isPresented: Bool
    @Environment(\.modelContext) private var modelContext
    
    let entry: JournalEntry?
    let streakDay: Int
    var onDismiss: (() -> Void)?
    
    @State private var content: String = ""
    @State private var selectedMood: EmotionType = .neutral
    @State private var gratitude: String = ""
    @State private var challenge: String = ""
    @State private var victory: String = ""
    @State private var isPrivate: Bool = false
    @State private var showPrompts = false
    
    private var isEditing: Bool { entry != nil }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // 心情选择
                    MoodSelector(selectedMood: $selectedMood)
                    
                    // 主要内容
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("今天怎么样？")
                                .font(.subheadline)
                                .foregroundColor(.textSecondary)
                            
                            Spacer()
                            
                            Button(action: { showPrompts = true }) {
                                HStack(spacing: 4) {
                                    Image(systemName: "lightbulb.fill")
                                    Text("提示")
                                }
                                .font(.caption)
                                .foregroundColor(.primaryCyan)
                            }
                        }
                        
                        TextEditor(text: $content)
                            .frame(minHeight: 150)
                            .padding(12)
                            .background(Color.backgroundCard)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    
                    // 感恩
                    OptionalSection(
                        title: "今天感恩的事",
                        icon: "heart.fill",
                        color: .gold,
                        text: $gratitude
                    )
                    
                    // 挑战
                    OptionalSection(
                        title: "今天的挑战",
                        icon: "flag.fill",
                        color: .warning,
                        text: $challenge
                    )
                    
                    // 胜利
                    OptionalSection(
                        title: "今天的胜利",
                        icon: "trophy.fill",
                        color: .success,
                        text: $victory
                    )
                    
                    // 隐私设置
                    Toggle(isOn: $isPrivate) {
                        HStack {
                            Image(systemName: "lock.fill")
                                .foregroundColor(.textMuted)
                            Text("设为私密日记")
                                .foregroundColor(.textPrimary)
                        }
                    }
                    .tint(.primaryCyan)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.backgroundCard)
                    )
                    
                    Spacer(minLength: 50)
                }
                .padding()
            }
            .background(Color.backgroundDark)
            .navigationTitle(isEditing ? "编辑日记" : "新日记")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button("保存") {
                        saveEntry()
                    }
                    .disabled(content.isEmpty)
                }
            }
        }
        .sheet(isPresented: $showPrompts) {
            PromptsSheet(isPresented: $showPrompts) { prompt in
                content = prompt.question + "\n\n"
            }
        }
        .onAppear {
            if let entry = entry {
                content = entry.content
                selectedMood = EmotionType(rawValue: entry.mood) ?? .neutral
                gratitude = entry.gratitude ?? ""
                challenge = entry.challenge ?? ""
                victory = entry.victory ?? ""
                isPrivate = entry.isPrivate
            }
        }
    }
    
    private func saveEntry() {
        if let entry = entry {
            // 更新现有日记
            entry.content = content
            entry.mood = selectedMood.rawValue
            entry.gratitude = gratitude.isEmpty ? nil : gratitude
            entry.challenge = challenge.isEmpty ? nil : challenge
            entry.victory = victory.isEmpty ? nil : victory
            entry.isPrivate = isPrivate
            entry.updatedAt = Date()
        } else {
            // 创建新日记
            let newEntry = JournalEntry(
                content: content,
                mood: selectedMood.rawValue,
                gratitude: gratitude.isEmpty ? nil : gratitude,
                challenge: challenge.isEmpty ? nil : challenge,
                victory: victory.isEmpty ? nil : victory,
                streakDay: streakDay,
                isPrivate: isPrivate
            )
            modelContext.insert(newEntry)
        }

        let descriptor = FetchDescriptor<JournalEntry>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        if let entries = try? modelContext.fetch(descriptor) {
            _ = AchievementService.updateAfterJournalSave(entries: entries, in: modelContext)
        }
        
        dismiss()
    }
    
    private func dismiss() {
        if let onDismiss = onDismiss {
            onDismiss()
        } else {
            isPresented = false
        }
    }
}

// MARK: - Mood Selector

struct MoodSelector: View {
    @Binding var selectedMood: EmotionType
    
    let moods: [EmotionType] = [.sad, .anxious, .neutral, .excited]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("今天的心情")
                .font(.subheadline)
                .foregroundColor(.textSecondary)
            
            HStack(spacing: 16) {
                ForEach(moods) { mood in
                    Button(action: { selectedMood = mood }) {
                        VStack(spacing: 4) {
                            Text(mood.emoji)
                                .font(.title)
                            Text(mood.rawValue)
                                .font(.caption2)
                                .foregroundColor(selectedMood == mood ? .textPrimary : .textMuted)
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(selectedMood == mood ? Color(hex: mood.color).opacity(0.2) : Color.clear)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(selectedMood == mood ? Color(hex: mood.color) : Color.clear, lineWidth: 2)
                        )
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.backgroundCard)
        )
    }
}

// MARK: - Optional Section

struct OptionalSection: View {
    let title: String
    let icon: String
    let color: Color
    @Binding var text: String
    
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button(action: { withAnimation { isExpanded.toggle() } }) {
                HStack {
                    Image(systemName: icon)
                        .foregroundColor(color)
                    
                    Text(title)
                        .font(.subheadline)
                        .foregroundColor(.textPrimary)
                    
                    Spacer()
                    
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(.textMuted)
                }
            }
            
            if isExpanded {
                TextField("写点什么...", text: $text, axis: .vertical)
                    .lineLimit(3...6)
                    .padding(12)
                    .background(Color.backgroundSecondary)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.backgroundCard)
        )
        .onAppear {
            isExpanded = !text.isEmpty
        }
    }
}

// MARK: - Prompts Sheet

struct PromptsSheet: View {
    @Binding var isPresented: Bool
    let onSelect: (JournalPrompt) -> Void
    
    @State private var selectedCategory: JournalPrompt.PromptCategory = .reflection
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                // 分类选择
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(JournalPrompt.PromptCategory.allCases, id: \.self) { category in
                            Button(action: { selectedCategory = category }) {
                                Text(category.rawValue)
                                    .font(.subheadline)
                                    .foregroundColor(selectedCategory == category ? .backgroundDark : .textPrimary)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(
                                        Capsule()
                                            .fill(selectedCategory == category ? Color.primaryCyan : Color.backgroundCard)
                                    )
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                
                // 提示列表
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(JournalPrompt.prompts(for: selectedCategory), id: \.id) { prompt in
                            Button(action: {
                                onSelect(prompt)
                                isPresented = false
                            }) {
                                Text(prompt.question)
                                    .font(.subheadline)
                                    .foregroundColor(.textPrimary)
                                    .multilineTextAlignment(.leading)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding()
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color.backgroundCard)
                                    )
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.top)
            .background(Color.backgroundDark)
            .navigationTitle("写作提示")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") {
                        isPresented = false
                    }
                }
            }
        }
    }
}

#Preview {
    JournalView()
        .environmentObject(AppState())
}
