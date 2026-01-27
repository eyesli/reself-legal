//
//  SettingsView.swift
//  ReSelf
//
//  设置页面视图
//

import SwiftUI

struct PersonalCenterView: View {
    @EnvironmentObject var appState: AppState
    @State private var showExportAlert = false
    @State private var showResetAlert = false
    private let dividerInset: CGFloat = 52
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.backgroundDark.ignoresSafeArea()
                
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 18) {
                        ProfileHeaderCard(
                            currentStreak: appState.currentStreak,
                            bestStreak: appState.bestStreak,
                            themeColor: appState.themeColor.color
                        )
                        .padding(.top, 8)
                        
                        privacyCard
                        notificationCard
                        appearanceCard
                        dataCard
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
    }

    // MARK: - Cards

    private var privacyCard: some View {
        SettingsCard {
            ToggleMenuRow(
                icon: BiometricService.shared.biometricIcon,
                title: BiometricService.shared.biometricTypeName,
                subtitle: "使用生物识别解锁应用",
                isOn: $appState.isBiometricEnabled,
                tint: appState.themeColor.color,
                isEnabled: BiometricService.shared.isBiometricAvailable
            )

            Divider()
                .padding(.leading, dividerInset)

            NavigationLink {
                AppIconSettingsView()
                    .toolbar(.visible, for: .navigationBar)
            } label: {
                NavigationMenuRow(
                    icon: "app.fill",
                    title: "应用图标",
                    subtitle: appState.appIconStyle.displayName
                )
            }
            .buttonStyle(.plain)
        }
    }

    private var notificationCard: some View {
        SettingsCard {
            ToggleMenuRow(
                icon: "bell.fill",
                title: "每日提醒",
                subtitle: "提醒你记录想法和感受",
                isOn: $appState.isDailyReminderEnabled,
                tint: appState.themeColor.color
            )

            if appState.isDailyReminderEnabled {
                Divider()
                    .padding(.leading, dividerInset)

                CompactDatePickerRow(
                    title: "提醒时间",
                    selection: $appState.dailyReminderTime,
                    tint: appState.themeColor.color
                )
            }
        }
    }

    private var appearanceCard: some View {
        SettingsCard {
            NavigationLink {
                ThemeSettingsView()
                    .toolbar(.visible, for: .navigationBar)
            } label: {
                NavigationMenuRow(
                    icon: "paintpalette.fill",
                    title: "主题颜色",
                    subtitle: appState.themeColor.displayName
                )
            }
            .buttonStyle(.plain)
        }
    }

    private var dataCard: some View {
        SettingsCard {
            Button(action: exportData) {
                ActionMenuRow(
                    icon: "square.and.arrow.up.fill",
                    title: "导出数据",
                    subtitle: "导出所有记录为 JSON 文件"
                )
            }
            .buttonStyle(.plain)

            Divider()
                .padding(.leading, dividerInset)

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
    let currentStreak: Int
    let bestStreak: Int
    let themeColor: Color
    
    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(themeColor.opacity(0.18))
                        .frame(width: 68, height: 68)
                    
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 36))
                        .foregroundColor(themeColor)
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    Text("欢迎回来")
                        .font(.headline)
                        .foregroundColor(.textSecondary)
                    
                    Text("你正在成为更好的自己")
                        .font(.title3.weight(.semibold))
                        .foregroundColor(.textPrimary)
                }
                
                Spacer()
            }
            
            HStack(spacing: 12) {
                ProfileStatBadge(
                    title: "当前连续",
                    value: "\(currentStreak) 天",
                    color: themeColor
                )
                
                ProfileStatBadge(
                    title: "历史最佳",
                    value: "\(bestStreak) 天",
                    color: .primaryCyan
                )
            }
        }
        .padding(22)
        .background(
            RoundedRectangle(cornerRadius: 26)
                .fill(Color.backgroundCard)
                .shadow(color: Color.black.opacity(0.05), radius: 20, x: 0, y: 10)
        )
    }
}

private struct ProfileStatBadge: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.textMuted)
            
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

// MARK: - App Icon Settings View

struct AppIconSettingsView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        List {
            Section {
                Text("选择一个图标来伪装应用。其他人看到时不会知道这是什么应用。")
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)
            }
            .listRowBackground(Color.clear)
            
            Section {
                ForEach(AppIconStyle.allCases, id: \.rawValue) { style in
                    Button(action: { appState.appIconStyle = style }) {
                        HStack(spacing: 16) {
                            // 图标预览
                            ZStack {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.backgroundSecondary)
                                    .frame(width: 50, height: 50)
                                
                                Image(systemName: style.iconPreview)
                                    .font(.title2)
                                    .foregroundColor(.primaryCyan)
                            }
                            
                            Text(style.displayName)
                                .foregroundColor(.textPrimary)
                            
                            Spacer()
                            
                            if appState.appIconStyle == style {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.primaryCyan)
                            }
                        }
                    }
                }
            }
            .listRowBackground(Color.backgroundCard)
        }
        .scrollContentBackground(.hidden)
        .background(Color.backgroundDark)
        .navigationTitle("应用图标")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }
}

// MARK: - Theme Settings View

struct ThemeSettingsView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        List {
            Section {
                ForEach(ThemeColor.allCases, id: \.rawValue) { theme in
                    Button(action: { appState.themeColor = theme }) {
                        HStack(spacing: 16) {
                            Circle()
                                .fill(theme.color)
                                .frame(width: 30, height: 30)
                            
                            Text(theme.displayName)
                                .foregroundColor(.textPrimary)
                            
                            Spacer()
                            
                            if appState.themeColor == theme {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(theme.color)
                            }
                        }
                    }
                }
            }
            .listRowBackground(Color.backgroundCard)
        }
        .scrollContentBackground(.hidden)
        .background(Color.backgroundDark)
        .navigationTitle("主题颜色")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }
}

// MARK: - About View

struct AboutView: View {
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
        .background(Color.backgroundDark)
        .navigationTitle("关于")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }
}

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
}
