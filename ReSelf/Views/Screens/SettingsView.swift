//
//  SettingsView.swift
//  ReSelf
//
//  设置页面视图
//

import SwiftUI
import SwiftData
import StoreKit

struct PersonalCenterView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @EnvironmentObject var supporterManager: SupporterManager
    @Environment(\.modelContext) private var modelContext
    @Query private var userSettings: [UserSettings]
    @AppStorage("cloudSyncEnabled") private var isCloudSyncEnabled = false
    @State private var showExportAlert = false
    @State private var showResetAlert = false
    @State private var showPaywall = false
    @State private var showOnboarding = false
    @State private var showSubscriptionSheet = false
    @State private var showNicknameEditor = false
    private let vipEntryEnabled = false
    private let dividerInset: CGFloat = 52
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.backgroundDark.ignoresSafeArea()
                
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 18) {
                        if vipEntryEnabled {
                            vipMemberCard
                                .padding(.top, 8)
                        }

                        ProfileHeaderCard(
                            displayName: profileDisplayName,
                            hasProfileName: hasProfileName,
                            currentStreak: appState.currentStreak,
                            bestStreak: appState.bestStreak,
                            themeColor: Color.primaryCyan
                        )
                        .padding(.top, vipEntryEnabled ? 0 : 8)

                        profileCard

                        if vipEntryEnabled {
                            vipServiceCard
                        }
                        dataCard
                        supporterCard
                        aboutCard
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 40)
                }
                .scrollBounceBehavior(.basedOnSize, axes: .vertical)
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .navigationBar)
        }
        .alert("导出成功", isPresented: $showExportAlert) {
            Button("好的", role: .cancel) {}
        } message: {
            Text("数据已导出到文件应用")
        }
        .alert("确认重置", isPresented: $showResetAlert) {
            Button("取消", role: .cancel) {}
            Button("重置", role: .destructive) {
                resetAllData()
            }
        } message: {
            Text("此操作将删除所有数据，且无法恢复。确定要继续吗？")
        }
        .sheet(isPresented: $showSubscriptionSheet) {
            NavigationStack {
                VIPSubscriptionView(showsCloseButton: true)
                    .environmentObject(subscriptionManager)
            }
        }
        .sheet(isPresented: $showPaywall) {
            NavigationStack {
                VIPSubscriptionView(showsCloseButton: true)
                    .environmentObject(subscriptionManager)
            }
        }
        .sheet(isPresented: $showOnboarding) {
            OnboardingView(showOnboarding: $showOnboarding)
        }
        .sheet(isPresented: $showNicknameEditor) {
            NavigationStack {
                NicknameEditorSheet(settings: userSettings.first)
            }
        }
    }

    // MARK: - Cards

    private var vipMemberCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Text(subscriptionManager.state.isActive ? "VIP 会员" : "免费用户")
                            .font(.headline.weight(.semibold))
                            .foregroundColor(.textPrimary)

                        if subscriptionManager.state.isActive {
                            Text("已激活")
                                .font(.caption2.weight(.semibold))
                                .foregroundColor(.inkDark)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule()
                                        .fill(LinearGradient.goldGradient)
                                )
                        }
                    }

                    Text(vipStatusText)
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }

                Spacer()

                Button(action: { showSubscriptionSheet = true }) {
                    Text(subscriptionManager.state.isActive ? "管理订阅" : "升级VIP")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.inkDark)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(LinearGradient.goldGradient)
                        )
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 10) {
                vipBadge(title: "云同步", icon: "icloud.fill")
                vipBadge(title: "高风险提醒", icon: "exclamationmark.triangle.fill")
                vipBadge(title: "高级统计", icon: "chart.line.uptrend.xyaxis")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.backgroundCard)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(LinearGradient.goldGradient.opacity(0.12))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(0.06), lineWidth: 1)
                )
        )
        .shadow(color: Color.black.opacity(0.06), radius: 16, x: 0, y: 10)
    }

    private func vipBadge(title: String, icon: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(.primaryAmber)
            Text(title)
                .font(.caption2)
                .foregroundColor(.textSecondary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(Color.backgroundSecondary.opacity(0.9))
        )
    }

    private var vipServiceCard: some View {
        SettingsCard {
            NavigationLink {
                VIPSubscriptionView()
                    .environmentObject(subscriptionManager)
                    .toolbar(.visible, for: .navigationBar)
            } label: {
                NavigationMenuRow(
                    icon: "crown.fill",
                    title: "订阅服务",
                    subtitle: "查看方案与管理订阅"
                )
            }
            .buttonStyle(.plain)

            Divider()
                .padding(.leading, dividerInset)

            Button(action: { showPaywall = true }) {
                ActionMenuRow(
                    icon: "lock.fill",
                    title: "付费墙",
                    subtitle: "查看 VIP 权益",
                    trailingIcon: "arrow.up.right"
                )
            }
            .buttonStyle(.plain)

            Divider()
                .padding(.leading, dividerInset)

            if subscriptionManager.state.isActive {
                ToggleMenuRow(
                    icon: "icloud.fill",
                    title: "云同步服务",
                    subtitle: isCloudSyncEnabled ? "已开启" : "未开启",
                    isOn: $isCloudSyncEnabled,
                    tint: Color.primaryCyan
                )
            } else {
                Button(action: { showPaywall = true }) {
                    ActionMenuRow(
                        icon: "icloud.fill",
                        title: "云同步服务",
                        subtitle: "VIP 专享",
                        trailingIcon: "lock.fill"
                    )
                }
                .buttonStyle(.plain)
            }

            Divider()
                .padding(.leading, dividerInset)

            if subscriptionManager.state.isActive {
                NavigationLink {
                    PremiumContentView()
                        .toolbar(.visible, for: .navigationBar)
                } label: {
                    NavigationMenuRow(
                        icon: "sparkles",
                        title: "专业指导内容",
                        subtitle: "精选课程与主题内容"
                    )
                }
                .buttonStyle(.plain)
            } else {
                Button(action: { showPaywall = true }) {
                    ActionMenuRow(
                        icon: "sparkles",
                        title: "专业指导内容",
                        subtitle: "VIP 专享",
                        trailingIcon: "lock.fill"
                    )
                }
                .buttonStyle(.plain)
            }

            Divider()
                .padding(.leading, dividerInset)

            if subscriptionManager.state.isActive {
                NavigationLink {
                    HighRiskAlertView()
                        .toolbar(.visible, for: .navigationBar)
                } label: {
                    NavigationMenuRow(
                        icon: "exclamationmark.triangle.fill",
                        title: "高风险提醒",
                        subtitle: "风险时段分析与提醒服务"
                    )
                }
                .buttonStyle(.plain)
            } else {
                Button(action: { showPaywall = true }) {
                    ActionMenuRow(
                        icon: "exclamationmark.triangle.fill",
                        title: "高风险提醒",
                        subtitle: "VIP 专享",
                        trailingIcon: "lock.fill"
                    )
                }
                .buttonStyle(.plain)
            }

            Divider()
                .padding(.leading, dividerInset)

            if subscriptionManager.state.isActive {
                NavigationLink {
                    AdvancedStatsView()
                        .environmentObject(appState)
                        .toolbar(.visible, for: .navigationBar)
                } label: {
                    NavigationMenuRow(
                        icon: "chart.bar.fill",
                        title: "高级统计",
                        subtitle: "更长周期与更细维度"
                    )
                }
                .buttonStyle(.plain)
            } else {
                Button(action: { showPaywall = true }) {
                    ActionMenuRow(
                        icon: "chart.bar.fill",
                        title: "高级统计",
                        subtitle: "VIP 专享",
                        trailingIcon: "lock.fill"
                    )
                }
                .buttonStyle(.plain)
            }

            Divider()
                .padding(.leading, dividerInset)

            Button(action: { showOnboarding = true }) {
                ActionMenuRow(
                    icon: "sparkles.rectangle.stack",
                    title: "新手引导",
                    subtitle: "重新体验引导流程"
                )
            }
            .buttonStyle(.plain)
        }
    }

    private var vipStatusText: String {
        if subscriptionManager.state.isActive {
            if let date = subscriptionManager.state.expirationDate {
                return "有效期至 \(date.formatted(date: .abbreviated, time: .omitted))"
            }
            return "会员已激活"
        }
        return "升级解锁云同步、高风险提醒与专业内容"
    }

    private var profileDisplayName: String? {
        let trimmed = userSettings.first?.username?.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed?.isEmpty == false ? trimmed : nil
    }

    private var hasProfileName: Bool {
        profileDisplayName != nil
    }

    private var profileCard: some View {
        SettingsCard {
            Button(action: { showNicknameEditor = true }) {
                ActionMenuRow(
                    icon: "person.fill",
                    title: "昵称",
                    subtitle: profileDisplayName ?? "未设置",
                    trailingIcon: "chevron.right"
                )
            }
            .buttonStyle(.plain)
        }
    }


    private var dataCard: some View {
        SettingsCard {
            if vipEntryEnabled {
                if subscriptionManager.state.isActive {
                    Button(action: exportData) {
                        ActionMenuRow(
                            icon: "square.and.arrow.up.fill",
                            title: "导出数据",
                            subtitle: "导出所有记录为 JSON 文件"
                        )
                    }
                    .buttonStyle(.plain)
                } else {
                    Button(action: { showPaywall = true }) {
                        ActionMenuRow(
                            icon: "square.and.arrow.up.fill",
                            title: "导出数据",
                            subtitle: "VIP 专享",
                            trailingIcon: "lock.fill"
                        )
                    }
                    .buttonStyle(.plain)
                }

                Divider()
                    .padding(.leading, dividerInset)
            }

            Button(action: { showResetAlert = true }) {
                ActionMenuRow(
                    icon: "trash.fill",
                    title: "重置所有数据",
                    subtitle: "删除所有记录和设置",
                    isDestructive: true
                )
            }
            .buttonStyle(.plain)
        }
    }

    private var aboutCard: some View {
        SettingsCard {
            NavigationLink {
                AboutView()
                    .toolbar(.visible, for: .navigationBar)
            } label: {
                NavigationMenuRow(
                    icon: "info.circle.fill",
                    title: "关于 ReSelf",
                    subtitle: "版本 1.0.0"
                )
            }
            .buttonStyle(.plain)

            Divider()
                .padding(.leading, dividerInset)

            Link(destination: URL(string: "https://example.com/privacy")!) {
                ActionMenuRow(
                    icon: "hand.raised.fill",
                    title: "隐私政策",
                    subtitle: nil,
                    trailingIcon: "arrow.up.right"
                )
            }
            .buttonStyle(.plain)

            Divider()
                .padding(.leading, dividerInset)

            Link(destination: URL(string: "https://example.com/terms")!) {
                ActionMenuRow(
                    icon: "doc.text.fill",
                    title: "使用条款",
                    subtitle: nil,
                    trailingIcon: "arrow.up.right"
                )
            }
            .buttonStyle(.plain)
        }
    }

    private var supporterCard: some View {
        VStack(spacing: 12) {
            Text("支持 ReSelf")
                .font(.headline.weight(.semibold))
                .foregroundColor(.textPrimary)

            Text("你的支持可以让我们持续维护与优化")
                .font(.caption)
                .foregroundColor(.textSecondary)

            Button(action: {
                Task { await supporterManager.purchase() }
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 14, weight: .semibold))
                    Text(supporterManager.product?.displayPrice ?? "打赏支持")
                        .font(.subheadline.weight(.semibold))
                }
                .foregroundColor(.inkDark)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(
                    Capsule()
                        .fill(LinearGradient.primaryGradient)
                )
            }
            .buttonStyle(.plain)
            .disabled(supporterManager.isLoading)

            if let message = supporterManager.lastPurchaseMessage {
                Text(message)
                    .font(.caption2)
                    .foregroundColor(.textMuted)
            }

            if let error = supporterManager.lastError {
                Text(error)
                    .font(.caption2)
                    .foregroundColor(.error)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.backgroundCard)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.primaryCyan.opacity(0.2), lineWidth: 1)
                )
        )
        .task {
            await supporterManager.loadProduct()
        }
    }
    
    private func exportData() {
        // TODO: 实现数据导出
        showExportAlert = true
    }
    
    private func resetAllData() {
        // TODO: 实现数据重置
        appState.resetStreak()
    }
}

// MARK: - Profile Header

private struct ProfileHeaderCard: View {
    let displayName: String?
    let hasProfileName: Bool
    let currentStreak: Int
    let bestStreak: Int
    let themeColor: Color
    
    var body: some View {
        VStack(spacing: 16) {
            HStack(alignment: .top, spacing: 16) {
                ZStack {
                    Circle()
                        .fill(themeColor.opacity(0.18))
                        .frame(width: 70, height: 70)

                    Circle()
                        .stroke(themeColor.opacity(0.35), lineWidth: 1)
                        .frame(width: 70, height: 70)

                    Text(initials)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(themeColor)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("欢迎回来")
                        .font(.headline)
                        .foregroundColor(.textSecondary)

                    Text(displayName ?? "未设置昵称")
                        .font(.title3.weight(.semibold))
                        .foregroundColor(.textPrimary)

                    Text(hasProfileName ? "已设置昵称，记录更清晰" : "设置昵称，让记录更有温度")
                        .font(.caption)
                        .foregroundColor(.textMuted)
                }

                Spacer(minLength: 0)
            }

            HStack(spacing: 12) {
                ProfileStatBadge(
                    icon: "flame.fill",
                    title: "当前连续",
                    value: "\(currentStreak) 天",
                    color: themeColor
                )

                ProfileStatBadge(
                    icon: "crown.fill",
                    title: "历史最佳",
                    value: "\(bestStreak) 天",
                    color: .primaryAmber
                )
            }
        }
        .padding(22)
        .background(
            RoundedRectangle(cornerRadius: 26)
                .fill(Color.backgroundCard)
                .overlay(
                    RoundedRectangle(cornerRadius: 26)
                        .fill(LinearGradient.cardGradient)
                        .opacity(0.25)
                )
        )
        .shadow(color: Color.black.opacity(0.06), radius: 20, x: 0, y: 10)
    }

    private var initials: String {
        if let name = displayName, let first = name.first {
            return String(first)
        }
        return "你"
    }
}

private struct ProfileStatBadge: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundColor(color)

                Text(title)
                    .font(.caption)
                    .foregroundColor(.textMuted)
            }

            Text(value)
                .font(.headline.weight(.semibold))
                .foregroundColor(.textPrimary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(color.opacity(0.16))
        )
    }
}

// MARK: - Settings Cards

private struct SettingsCard<Content: View>: View {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) {
            content
        }
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.backgroundCard)
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: Color.black.opacity(0.05), radius: 18, x: 0, y: 10)
    }
}

private struct NavigationMenuRow: View {
    let icon: String
    let title: String
    let subtitle: String?
    
    var body: some View {
        HStack(spacing: 12) {
            SettingRow(icon: icon, title: title, subtitle: subtitle)
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.textMuted)
        }
        .padding(16)
        .contentShape(Rectangle())
    }
}

private struct ActionMenuRow: View {
    let icon: String
    let title: String
    let subtitle: String?
    var isDestructive: Bool = false
    var trailingIcon: String? = nil
    
    var body: some View {
        HStack(spacing: 12) {
            SettingRow(icon: icon, title: title, subtitle: subtitle, isDestructive: isDestructive)
            
            Spacer()
            
            if let trailingIcon {
                Image(systemName: trailingIcon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.textMuted)
            }
        }
        .padding(16)
        .contentShape(Rectangle())
    }
}

private struct ToggleMenuRow: View {
    let icon: String
    let title: String
    let subtitle: String?
    @Binding var isOn: Bool
    let tint: Color
    var isEnabled: Bool = true
    
    var body: some View {
        HStack(spacing: 12) {
            SettingRow(icon: icon, title: title, subtitle: subtitle)
            
            Spacer()
            
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(tint)
        }
        .padding(16)
        .opacity(isEnabled ? 1 : 0.6)
        .disabled(!isEnabled)
        .contentShape(Rectangle())
    }
}

private struct CompactDatePickerRow: View {
    let title: String
    @Binding var selection: Date
    let tint: Color
    
    var body: some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.textPrimary)
            
            Spacer()
            
            DatePicker(
                "",
                selection: $selection,
                displayedComponents: .hourAndMinute
            )
            .labelsHidden()
            .datePickerStyle(.compact)
            .tint(tint)
        }
        .padding(16)
    }
}

// MARK: - Setting Row

struct SettingRow: View {
    let icon: String
    let title: String
    let subtitle: String?
    var isDestructive: Bool = false
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(isDestructive ? .error : .textPrimary)
                .frame(width: 28)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body)
                    .foregroundColor(isDestructive ? .error : .textPrimary)
                
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.textMuted)
                }
            }
        }
    }
}

// MARK: - About View

struct AboutView: View {
    @EnvironmentObject var appState: AppState
#if DEBUG
    @State private var debugTapCount = 0
    @State private var showDebugStreakAdjuster = false
#endif

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Logo
                VStack(spacing: 16) {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(LinearGradient.primaryGradient)
                    
                    Text("ReSelf")
                        .font(.title.weight(.bold))
                        .foregroundColor(.textPrimary)
                    
                    Text("自律成长助手")
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)
                    
                    Text("版本 1.0.0")
                        .font(.caption)
                        .foregroundColor(.textMuted)
#if DEBUG
                        .onTapGesture {
                            debugTapCount += 1
                            if debugTapCount >= 5 {
                                debugTapCount = 0
                                showDebugStreakAdjuster = true
                            }
                        }
#endif
                }
                .padding(.top, 40)
                
                // 描述
                VStack(spacing: 16) {
                    Text("ReSelf 是一款帮助你提升自控力、记录自律过程、戒除不良习惯并建立正向生活习惯的工具。")
                        .font(.body)
                        .foregroundColor(.textSecondary)
                        .multilineTextAlignment(.center)
                    
                    Text("我们相信每个人都有能力改变自己，成为更好的自己。")
                        .font(.body)
                        .foregroundColor(.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 32)
                
                // 特点
                VStack(spacing: 16) {
                    FeatureItem(icon: "lock.fill", title: "隐私优先", description: "所有数据本地存储，不上传云端")
                    FeatureItem(icon: "chart.line.uptrend.xyaxis", title: "数据驱动", description: "通过数据分析帮助你理解行为模式")
                    FeatureItem(icon: "trophy.fill", title: "成就激励", description: "里程碑和成就系统持续激励你")
                    FeatureItem(icon: "heart.fill", title: "心理支持", description: "工具箱帮助你度过困难时刻")
                }
                .padding(.horizontal)
                
                Spacer(minLength: 50)
            }
        }
#if DEBUG
        .sheet(isPresented: $showDebugStreakAdjuster) {
            DebugStreakAdjuster()
                .environmentObject(appState)
        }
#endif
        .background(Color.backgroundDark)
        .navigationTitle("关于")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }
}

private struct NicknameEditorSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let settings: UserSettings?
    @State private var nickname: String

    init(settings: UserSettings?) {
        self.settings = settings
        _nickname = State(initialValue: settings?.username ?? "")
    }

    private var trimmedName: String {
        nickname.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 8) {
                Text("设置昵称")
                    .font(.headline)
                    .foregroundColor(.textPrimary)

                Text("用于个人中心展示，后续登录可同步")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }

            TextField("输入昵称", text: $nickname)
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.backgroundSecondary)
                )
                .padding(.horizontal, 16)

            Spacer()
        }
        .padding(.top, 24)
        .background(Color.backgroundDark.ignoresSafeArea())
        .navigationTitle("昵称")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("取消") { dismiss() }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("保存") { saveNickname() }
                    .disabled(trimmedName.isEmpty)
            }
        }
    }

    private func saveNickname() {
        let value = trimmedName
        if let settings = settings {
            settings.username = value
            settings.updatedAt = Date()
        } else {
            let newSettings = UserSettings(username: value)
            modelContext.insert(newSettings)
        }
        dismiss()
    }
}

#if DEBUG
private struct DebugStreakAdjuster: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var days: Int = 0

    private let maxDays = 365

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                VStack(spacing: 8) {
                    Text("测试：坚持天数")
                        .font(.headline)
                        .foregroundColor(.textPrimary)

                    Text("\(days) 天")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(.textPrimary)
                }
                .padding(.top, 16)

                Slider(value: Binding(
                    get: { Double(days) },
                    set: { days = Int($0.rounded()) }
                ), in: 0...Double(maxDays), step: 1)
                .tint(.primaryCyan)

                HStack(spacing: 12) {
                    Button("重置为 0 天") {
                        days = 0
                        applyDays()
                    }
                    .buttonStyle(.bordered)

                    Button("应用") {
                        applyDays()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.primaryCyan)
                }

                Text("提示：该功能仅在 DEBUG 可用")
                    .font(.caption)
                    .foregroundColor(.textMuted)

                Spacer()
            }
            .padding(24)
            .background(Color.backgroundDark.ignoresSafeArea())
            .navigationTitle("手动调整")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { dismiss() }
                }
            }
        }
        .onAppear {
            days = appState.currentStreak
        }
    }

    private func applyDays() {
        let targetDate = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        appState.setStartDate(targetDate)
    }
}
#endif

struct FeatureItem: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.primaryCyan.opacity(0.15))
                    .frame(width: 44, height: 44)
                
                Image(systemName: icon)
                    .foregroundColor(.primaryCyan)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.textPrimary)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.textMuted)
            }
            
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.backgroundCard)
        )
    }
}

// MARK: - Onboarding View

struct OnboardingView: View {
    @Binding var showOnboarding: Bool
    @State private var currentPage = 0
    
    let pages: [(title: String, subtitle: String, icon: String)] = [
        ("欢迎使用 ReSelf", "你的自律成长助手", "leaf.fill"),
        ("追踪你的进步", "记录每一天的坚持，见证自己的成长", "chart.line.uptrend.xyaxis"),
        ("理解你的模式", "通过数据分析，了解触发因素和情绪变化", "brain.head.profile"),
        ("获得支持", "在困难时刻，工具箱帮助你度过难关", "lifepreserver.fill"),
        ("保护你的隐私", "所有数据本地存储，支持图标伪装", "lock.shield.fill")
    ]
    
    var body: some View {
        ZStack {
            Color.backgroundDark.ignoresSafeArea()
            
            VStack {
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPage(
                            title: pages[index].title,
                            subtitle: pages[index].subtitle,
                            icon: pages[index].icon
                        )
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .automatic))
                
                // 按钮
                Button(action: {
                    if currentPage < pages.count - 1 {
                        withAnimation {
                            currentPage += 1
                        }
                    } else {
                        showOnboarding = false
                    }
                }) {
                    Text(currentPage < pages.count - 1 ? "继续" : "开始使用")
                        .font(.headline)
                        .foregroundColor(.inkDark)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            Capsule()
                                .fill(LinearGradient.primaryGradient)
                        )
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 40)
            }
        }
    }
}

struct OnboardingPage: View {
    let title: String
    let subtitle: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // 图标
            ZStack {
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
                
                Image(systemName: icon)
                    .font(.system(size: 80))
                    .foregroundStyle(LinearGradient.primaryGradient)
            }
            
            // 文字
            VStack(spacing: 16) {
                Text(title)
                    .font(.title.weight(.bold))
                    .foregroundColor(.textPrimary)
                    .multilineTextAlignment(.center)
                
                Text(subtitle)
                    .font(.body)
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 32)
            
            Spacer()
            Spacer()
        }
    }
}

#Preview {
    PersonalCenterView()
        .environmentObject(AppState())
        .environmentObject(SubscriptionManager())
        .environmentObject(SupporterManager())
}
