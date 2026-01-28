//
//  ContentView.swift
//  ReSelf
//
//  主视图容器 - Tab Bar 导航
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedRecordsTab: RecordsTab = .journal
    @State private var isShowingNotifications = false
    
    var body: some View {
        VStack(spacing: 0) {
            if shouldShowModePicker {
                modeTopBar
            }
            
            Group {
                if appState.appMode == .standard {
                    standardTabBar
                } else {
                    recordsModeView
                }
            }
        }
        .tint(appState.themeColor.color)
        .onChange(of: appState.appMode) { _, mode in
            if mode == .standard {
                appState.selectedTab = .home
                selectedRecordsTab = .journal
            }
        }
        .sheet(isPresented: $isShowingNotifications) {
            NavigationStack {
                NotificationsView()
                    .environmentObject(appState)
            }
        }
    }

    private var standardTabBar: some View {
        TabView(selection: $appState.selectedTab) {
            HomeView()
                .tabItem {
                    Label("首页", systemImage: "house.fill")
                }
                .tag(AppTab.home)
            
            AchievementsView()
                .tabItem {
                    Label("成就", systemImage: "trophy.fill")
                }
                .tag(AppTab.achievements)
            
            ToolboxView()
                .tabItem {
                    Label("工具箱", systemImage: "briefcase.fill")
                }
                .tag(AppTab.toolbox)
            
            PersonalCenterView()
                .tabItem {
                    Label("个人中心", systemImage: "person.crop.circle.fill")
                }
                .tag(AppTab.profile)
        }
    }

    private var recordsModeView: some View {
        recordsTabBar
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.backgroundDark.ignoresSafeArea())
    }

    private var recordsTabBar: some View {
        TabView(selection: $selectedRecordsTab) {
            JournalView()
                .tabItem {
                    Label("日记", systemImage: "book.fill")
                }
                .tag(RecordsTab.journal)
            
            RelapseView()
                .tabItem {
                    Label("复发分析", systemImage: "chart.bar.fill")
                }
                .tag(RecordsTab.relapse)
        }
    }

    private var shouldShowModePicker: Bool {
        appState.appMode == .records || appState.selectedTab == .home
    }
    
    private var modeTopBar: some View {
        HStack(spacing: 12) {
            Color.clear
                .frame(width: 36, height: 36)
            
            Spacer(minLength: 0)
            
            modePicker
                .frame(width: 220)
            
            Spacer(minLength: 0)
            
            modeTopBarTrailing
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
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

    private var modeTopBarTrailing: some View {
        Group {
            if appState.appMode == .standard, appState.selectedTab == .home {
                notificationButton
            } else {
                Color.clear
                    .frame(width: 36, height: 36)
            }
        }
    }
    
    private var notificationButton: some View {
        Button(action: { isShowingNotifications = true }) {
            ZStack(alignment: .topTrailing) {
                Image(systemName: "bell")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.textPrimary)
                    .frame(width: 36, height: 36)
                    .background(
                        Circle()
                            .fill(Color.backgroundSecondary)
                    )
                    .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 4)
                
                if appState.unreadNotificationCount > 0 {
                    Circle()
                        .fill(Color.error)
                        .frame(width: 8, height: 8)
                        .overlay(
                            Circle()
                                .stroke(Color.backgroundDark, lineWidth: 1.5)
                        )
                        .offset(x: 5, y: -4)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("消息通知")
    }
    
    private var modePicker: some View {
        Picker("首页切换", selection: modeSelection) {
            ForEach(ModeSegment.allCases, id: \.self) { segment in
                Text(segment.title)
                    .tag(segment)
            }
        }
        .pickerStyle(.segmented)
        .controlSize(.small)
    }

    private var modeSelection: Binding<ModeSegment> {
        Binding(
            get: { appState.appMode == .records ? .records : .home },
            set: { newValue in
                switch newValue {
                case .home:
                    appState.appMode = .standard
                    appState.selectedTab = .home
                case .records:
                    appState.appMode = .records
                }
            }
        )
    }

}

private enum RecordsTab: String, Hashable {
    case journal
    case relapse
}

private enum ModeSegment: String, Hashable, CaseIterable {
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

#Preview {
    ContentView()
        .environmentObject(AppState())
        .environmentObject(SubscriptionManager())
}
