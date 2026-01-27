//
//  ContentView.swift
//  ReSelf
//
//  主视图容器 - Tab Bar 导航
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedTab: Tab = .home
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("首页", systemImage: "house.fill")
                }
                .tag(Tab.home)
            
            AchievementsView()
                .tabItem {
                    Label("成就", systemImage: "trophy.fill")
                }
                .tag(Tab.achievements)
            
            ToolboxView()
                .tabItem {
                    Label("工具箱", systemImage: "briefcase.fill")
                }
                .tag(Tab.toolbox)

            PersonalCenterView()
                .tabItem {
                    Label("个人中心", systemImage: "person.crop.circle.fill")
                }
                .tag(Tab.profile)
        }
        .tint(appState.themeColor.color)
    }
}

enum Tab: String {
    case home
    case achievements
    case toolbox
    case profile
}

#Preview {
    ContentView()
        .environmentObject(AppState())
}
