//
//  ToolboxView.swift
//  ReSelf
//
//  缓解冲动工具箱视图
//

import SwiftUI
import Combine
import SwiftData

struct ToolboxView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @State private var showBreathingGuide = false
    @State private var showMotivationCards = false
    @State private var showEmergencyContact = false
    @State private var showGoalReminder = false
    
    var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 16) {
                    // 紧急提示
                    EmergencyBanner()
                        .padding(.horizontal)
                    
                    // 主要工具
                    VStack(spacing: 16) {
                        Text("缓解工具")
                            .font(.headline)
                            .foregroundColor(.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                            ToolCard(
                                title: "呼吸训练",
                                subtitle: "4-7-8 放松呼吸",
                                icon: "wind",
                                color: .primaryCyan
                            ) {
                                showBreathingGuide = true
                            }
                            
                            ToolCard(
                                title: "目标提醒",
                                subtitle: "记住你为什么开始",
                                icon: "target",
                                color: .warning
                            ) {
                                showGoalReminder = true
                            }
                            
                            ToolCard(
                                title: "激励卡片",
                                subtitle: "获取力量和鼓励",
                                icon: "lightbulb.fill",
                                color: .gold
                            ) {
                                showMotivationCards = true
                            }
                            
                            ToolCard(
                                title: "紧急求助",
                                subtitle: "联系支持者",
                                icon: "phone.fill",
                                color: .error
                            ) {
                                showEmergencyContact = true
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    // 快速行动建议
                    QuickActionsCard()
                        .padding(.horizontal)
                    
                    // 难题卡片
                    DifficultQuestionsCard()
                        .padding(.horizontal)
                    
                    // 推荐活动
                    RecommendedActivitiesCard()
                        .padding(.horizontal)
                }
                .padding(.top, 8)
                .padding(.bottom, 8)
            }
            .scrollBounceBehavior(.basedOnSize, axes: .vertical)
            .background(Color.backgroundDark)
            .navigationTitle("工具箱")
        }
        .onAppear {
            _ = AchievementService.markToolboxUsed(in: modelContext)
        }
        .fullScreenCover(isPresented: $showBreathingGuide) {
            BreathingGuideView(isPresented: $showBreathingGuide)
        }
        .sheet(isPresented: $showMotivationCards) {
            MotivationCardSheet(isPresented: $showMotivationCards)
        }
        .sheet(isPresented: $showGoalReminder) {
            GoalReminderSheet(isPresented: $showGoalReminder)
        }
        .sheet(isPresented: $showEmergencyContact) {
            EmergencyContactSheet(isPresented: $showEmergencyContact)
        }
    }
}

// MARK: - Emergency Banner

struct EmergencyBanner: View {
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "heart.fill")
                    .foregroundColor(.error)
                
                Text("感到冲动？")
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                
                Spacer()
            }
            
            Text("深呼吸，你可以度过这一刻。记住，这种感觉会过去的。选择下面的工具来帮助你。")
                .font(.subheadline)
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.leading)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.error.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.error.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

// MARK: - Tool Card

struct ToolCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 56, height: 56)
                    
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundColor(color)
                }
                
                VStack(spacing: 4) {
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.textPrimary)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.textMuted)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.backgroundCard)
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Quick Actions Card

struct QuickActionsCard: View {
    let actions = [
        ("离开当前环境", "door.left.hand.open"),
        ("喝一杯水", "drop.fill"),
        ("做10个俯卧撑", "figure.strengthtraining.traditional"),
        ("给朋友发消息", "message.fill"),
        ("出门散步5分钟", "figure.walk"),
        ("冷水洗脸", "drop.circle.fill")
    ]
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("快速行动")
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                Spacer()
            }
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(actions, id: \.0) { action in
                    QuickActionItem(title: action.0, icon: action.1)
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

struct QuickActionItem: View {
    let title: String
    let icon: String
    @State private var isCompleted = false
    
    var body: some View {
        Button(action: {
            withAnimation {
                isCompleted.toggle()
            }
            HapticService.shared.success()
        }) {
            HStack(spacing: 8) {
                Image(systemName: isCompleted ? "checkmark.circle.fill" : icon)
                    .foregroundColor(isCompleted ? .success : .primaryCyan)
                
                Text(title)
                    .font(.caption)
                    .foregroundColor(isCompleted ? .success : .textPrimary)
                    .lineLimit(1)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isCompleted ? Color.success.opacity(0.15) : Color.backgroundSecondary)
            )
        }
    }
}

// MARK: - Difficult Questions Card

struct DifficultQuestionsCard: View {
    let questions = [
        "你想要的生活是什么样的？",
        "一年后的你会怎么看待今天的选择？",
        "这个冲动真的值得吗？",
        "你为什么开始这段旅程？",
        "你最想成为什么样的人？"
    ]
    
    @State private var currentQuestion = 0
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("难题卡片")
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                Spacer()
                
                Button(action: nextQuestion) {
                    Image(systemName: "arrow.clockwise")
                        .foregroundColor(.primaryCyan)
                }
            }
            
            Text(questions[currentQuestion])
                .font(.title3.weight(.medium))
                .foregroundColor(.textPrimary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.backgroundCard)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.primaryCyan.opacity(0.3), lineWidth: 1)
                )
        )
    }
    
    private func nextQuestion() {
        withAnimation {
            currentQuestion = (currentQuestion + 1) % questions.count
        }
        HapticService.shared.selectionChanged()
    }
}

// MARK: - Recommended Activities Card

struct RecommendedActivitiesCard: View {
    let activities = [
        ("运动", "figure.run", "消耗多余能量"),
        ("冥想", "brain.head.profile", "平静内心"),
        ("阅读", "book.fill", "转移注意力"),
        ("音乐", "music.note", "放松心情"),
        ("创作", "paintbrush.fill", "表达情感"),
        ("社交", "person.2.fill", "寻求支持")
    ]
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("推荐活动")
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                Spacer()
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(activities, id: \.0) { activity in
                        ActivityItem(
                            title: activity.0,
                            icon: activity.1,
                            subtitle: activity.2
                        )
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

struct ActivityItem: View {
    let title: String
    let icon: String
    let subtitle: String
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(Color.primaryCyan.opacity(0.15))
                    .frame(width: 48, height: 48)
                
                Image(systemName: icon)
                    .foregroundColor(.primaryCyan)
            }
            
            Text(title)
                .font(.caption.weight(.medium))
                .foregroundColor(.textPrimary)
            
            Text(subtitle)
                .font(.caption2)
                .foregroundColor(.textMuted)
        }
        .frame(width: 80)
    }
}

// MARK: - Breathing Guide View

struct BreathingGuideView: View {
    @Binding var isPresented: Bool
    @Environment(\.modelContext) private var modelContext
    
    @State private var phase: BreathingPhase = .inhale
    @State private var scale: CGFloat = 0.6
    @State private var countdown: Int = 4
    @State private var cycleCount = 0
    @State private var isActive = false
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack {
            Color.backgroundDark.ignoresSafeArea()
            
            VStack(spacing: 40) {
                // 关闭按钮
                HStack {
                    Button(action: { isPresented = false }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.textMuted)
                    }
                    Spacer()
                }
                .padding()
                
                Spacer()
                
                // 呼吸圆圈
                ZStack {
                    // 外圈
                    Circle()
                        .stroke(Color.primaryCyan.opacity(0.2), lineWidth: 4)
                        .frame(width: 250, height: 250)
                    
                    // 动画圆圈
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.primaryCyan.opacity(0.6), Color.primaryCyan.opacity(0.2)],
                                center: .center,
                                startRadius: 0,
                                endRadius: 125
                            )
                        )
                        .frame(width: 250, height: 250)
                        .scaleEffect(scale)
                    
                    // 倒计时
                    VStack(spacing: 8) {
                        Text("\(countdown)")
                            .font(.system(size: 60, weight: .bold, design: .rounded))
                            .foregroundColor(.textPrimary)
                        
                        Text(phase.instruction)
                            .font(.title3)
                            .foregroundColor(.textSecondary)
                    }
                }
                
                // 周期计数
                Text("已完成 \(cycleCount) 个周期")
                    .font(.subheadline)
                    .foregroundColor(.textMuted)
                
                Spacer()
                
                // 开始/暂停按钮
                Button(action: toggleBreathing) {
                    Text(isActive ? "暂停" : "开始")
                        .font(.headline)
                        .foregroundColor(.inkDark)
                        .padding(.horizontal, 60)
                        .padding(.vertical, 16)
                        .background(
                            Capsule()
                                .fill(LinearGradient.primaryGradient)
                        )
                }
                .padding(.bottom, 40)
            }
        }
        .onReceive(timer) { _ in
            if isActive {
                updateBreathing()
            }
        }
    }
    
    private func toggleBreathing() {
        isActive.toggle()
        if isActive && countdown == 0 {
            startNewPhase()
        }
    }
    
    private func updateBreathing() {
        if countdown > 1 {
            countdown -= 1
        } else {
            // 切换到下一阶段
            switch phase {
            case .inhale:
                phase = .hold
                countdown = 7
                withAnimation(.easeInOut(duration: 7)) {
                    // 保持
                }
            case .hold:
                phase = .exhale
                countdown = 8
                withAnimation(.easeInOut(duration: 8)) {
                    scale = 0.6
                }
            case .exhale:
                phase = .inhale
                countdown = 4
                cycleCount += 1
                _ = AchievementService.incrementBreathingCycle(in: modelContext)
                withAnimation(.easeInOut(duration: 4)) {
                    scale = 1.0
                }
            }
        }
        
        HapticService.shared.breathingRhythm()
    }
    
    private func startNewPhase() {
        phase = .inhale
        countdown = 4
        withAnimation(.easeInOut(duration: 4)) {
            scale = 1.0
        }
    }
}

enum BreathingPhase {
    case inhale, hold, exhale
    
    var instruction: String {
        switch self {
        case .inhale: return "吸气"
        case .hold: return "屏住"
        case .exhale: return "呼气"
        }
    }
}

// MARK: - Goal Reminder Sheet

struct GoalReminderSheet: View {
    @Binding var isPresented: Bool
    @EnvironmentObject var appState: AppState
    
    @AppStorage("userGoal") private var userGoal: String = ""
    @AppStorage("whyImportant") private var whyImportant: String = ""
    @AppStorage("idealLife") private var idealLife: String = ""
    
    @State private var isEditing = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // 目标
                    GoalSection(
                        title: "我的目标",
                        icon: "target",
                        content: userGoal,
                        placeholder: "写下你想要达成的目标...",
                        isEditing: isEditing,
                        onEdit: { userGoal = $0 }
                    )
                    
                    // 为什么重要
                    GoalSection(
                        title: "为什么这很重要",
                        icon: "heart.fill",
                        content: whyImportant,
                        placeholder: "这对你为什么重要...",
                        isEditing: isEditing,
                        onEdit: { whyImportant = $0 }
                    )
                    
                    // 理想生活
                    GoalSection(
                        title: "我想要的生活",
                        icon: "sun.max.fill",
                        content: idealLife,
                        placeholder: "描述你理想中的生活...",
                        isEditing: isEditing,
                        onEdit: { idealLife = $0 }
                    )
                }
                .padding()
            }
            .background(Color.backgroundDark)
            .navigationTitle("目标提醒")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("关闭") {
                        isPresented = false
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button(isEditing ? "完成" : "编辑") {
                        isEditing.toggle()
                    }
                }
            }
        }
    }
}

struct GoalSection: View {
    let title: String
    let icon: String
    let content: String
    let placeholder: String
    let isEditing: Bool
    let onEdit: (String) -> Void
    
    @State private var editText: String = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.primaryCyan)
                Text(title)
                    .font(.headline)
                    .foregroundColor(.textPrimary)
            }
            
            if isEditing {
                TextEditor(text: $editText)
                    .frame(minHeight: 100)
                    .padding(8)
                    .background(Color.backgroundSecondary)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .onChange(of: editText) { _, newValue in
                        onEdit(newValue)
                    }
                    .onAppear {
                        editText = content
                    }
            } else {
                Text(content.isEmpty ? placeholder : content)
                    .font(.body)
                    .foregroundColor(content.isEmpty ? .textMuted : .textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.backgroundCard)
        )
    }
}

// MARK: - Emergency Contact Sheet

struct EmergencyContactSheet: View {
    @Binding var isPresented: Bool
    
    @AppStorage("emergencyContact") private var emergencyContact: String = ""
    @State private var isEditing = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // 说明
                VStack(spacing: 12) {
                    Image(systemName: "person.2.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.primaryCyan)
                    
                    Text("紧急联系人")
                        .font(.title2.weight(.bold))
                        .foregroundColor(.textPrimary)
                    
                    Text("在困难时刻，联系一个你信任的人可以帮助你度过难关。")
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 40)
                
                // 联系人输入
                VStack(alignment: .leading, spacing: 8) {
                    Text("联系人电话或姓名")
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)
                    
                    TextField("输入联系人信息", text: $emergencyContact)
                        .textFieldStyle(.plain)
                        .padding()
                        .background(Color.backgroundCard)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(.horizontal)
                
                // 拨打按钮
                if !emergencyContact.isEmpty {
                    Button(action: callContact) {
                        HStack {
                            Image(systemName: "phone.fill")
                            Text("立即联系")
                        }
                        .font(.headline)
                        .foregroundColor(.inkDark)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 16)
                        .background(
                            Capsule()
                                .fill(LinearGradient.primaryGradient)
                        )
                    }
                }
                
                Spacer()
                
                // 提示
                Text("你的联系人信息仅保存在本地，不会上传到任何服务器。")
                    .font(.caption)
                    .foregroundColor(.textMuted)
                    .multilineTextAlignment(.center)
                    .padding()
            }
            .background(Color.backgroundDark)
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
    
    private func callContact() {
        // 尝试拨打电话
        let phoneNumber = emergencyContact.replacingOccurrences(of: " ", with: "")
        if let url = URL(string: "tel://\(phoneNumber)"),
           UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        }
    }
}

#Preview {
    ToolboxView()
        .environmentObject(AppState())
}
