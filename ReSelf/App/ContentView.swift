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
    
    var body: some View {
        Group {
            if appState.appMode == .standard {
                standardTabBar
                    .transition(
                        .asymmetric(
                            insertion: .move(edge: .leading).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        )
                    )
            } else {
                recordsTabBar
                    .transition(
                        .asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .trailing).combined(with: .opacity)
                        )
                    )
            }
        }
        .animation(.easeInOut(duration: 0.28), value: appState.appMode)
        .tint(appState.themeColor.color)
        .onChange(of: appState.appMode) { _, mode in
            if mode == .standard {
                appState.selectedTab = .home
                selectedRecordsTab = .journal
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
            
            RecordsExitView {
                appState.appMode = .standard
            }
            .tabItem {
                Label("退出记录", systemImage: "arrow.uturn.backward")
            }
            .tag(RecordsTab.exit)
        }
    }
}

private enum RecordsTab: String, Hashable {
    case journal
    case relapse
    case exit
}

private struct RecordsExitView: View {
    let onExit: () -> Void
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Image(systemName: "arrow.uturn.backward.circle.fill")
                    .font(.system(size: 56))
                    .foregroundColor(.primaryCyan)
                
                Text("返回标准模式")
                    .font(.title3.weight(.semibold))
                    .foregroundColor(.textPrimary)
                
                Text("回到首页、成就和工具箱")
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)
                
                Button(action: onExit) {
                    Text("返回首页")
                        .font(.headline)
                        .foregroundColor(.inkDark)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 14)
                        .background(
                            Capsule()
                                .fill(LinearGradient.primaryGradient)
                        )
                }
                .padding(.top, 6)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.backgroundDark.ignoresSafeArea())
            .navigationTitle("记录模式")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState())
}
