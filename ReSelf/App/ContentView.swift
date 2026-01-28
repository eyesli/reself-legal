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
    @State private var isShowingRecordsLoading = false
    @State private var isRecordsContentVisible = false
    @State private var recordsLoadingSeed = 0
    
    var body: some View {
        ZStack {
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
                    recordsModeView
                        .transition(
                            .asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .trailing).combined(with: .opacity)
                            )
                        )
                }
            }
            
            if isShowingRecordsLoading {
                RecordsLoadingView(themeColor: appState.themeColor.color)
                    .transition(.opacity)
                    .zIndex(2)
            }
        }
        .animation(.easeInOut(duration: 0.28), value: appState.appMode)
        .tint(appState.themeColor.color)
        .onChange(of: appState.appMode) { _, mode in
            if mode == .standard {
                appState.selectedTab = .home
                selectedRecordsTab = .journal
                isRecordsContentVisible = false
                isShowingRecordsLoading = false
            }
            
            if mode == .records {
                startRecordsLoading()
            }
        }
        .onAppear {
            if appState.appMode == .records {
                startRecordsLoading()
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
        VStack(spacing: 0) {
            recordsModeTopBar
            
            recordsTabBar
                .opacity(isRecordsContentVisible ? 1 : 0)
                .animation(.easeInOut(duration: 0.25), value: isRecordsContentVisible)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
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

    private var recordsModeTopBar: some View {
        HStack(spacing: 12) {
            Color.clear
                .frame(width: 36, height: 36)
            
            Spacer(minLength: 0)
            
            recordsModePicker
                .frame(width: 220)
            
            Spacer(minLength: 0)
            
            Color.clear
                .frame(width: 36, height: 36)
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

    private var recordsModePicker: some View {
        Picker("首页切换", selection: recordsModeSelection) {
            ForEach(ModeSegment.allCases, id: \.self) { segment in
                Text(segment.title)
                    .tag(segment)
            }
        }
        .pickerStyle(.segmented)
        .controlSize(.small)
    }

    private var recordsModeSelection: Binding<ModeSegment> {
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

    private func startRecordsLoading() {
        recordsLoadingSeed += 1
        let currentSeed = recordsLoadingSeed
        isRecordsContentVisible = false
        
        withAnimation(.easeOut(duration: 0.2)) {
            isShowingRecordsLoading = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            guard appState.appMode == .records, currentSeed == recordsLoadingSeed else { return }
            
            withAnimation(.easeInOut(duration: 0.25)) {
                isRecordsContentVisible = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                guard appState.appMode == .records, currentSeed == recordsLoadingSeed else { return }
                withAnimation(.easeOut(duration: 0.2)) {
                    isShowingRecordsLoading = false
                }
            }
        }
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

private struct RecordsLoadingView: View {
    let themeColor: Color
    @State private var animateIcon = false
    @State private var glowPulse = false
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.backgroundDark, Color.backgroundCard],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            Circle()
                .fill(themeColor.opacity(0.18))
                .frame(width: 240, height: 240)
                .blur(radius: 60)
                .offset(x: -80, y: -140)
                .scaleEffect(glowPulse ? 1.05 : 0.9)
            
            Circle()
                .fill(Color.primaryAmber.opacity(0.16))
                .frame(width: 200, height: 200)
                .blur(radius: 70)
                .offset(x: 90, y: 140)
                .scaleEffect(glowPulse ? 0.95 : 1.08)
            
            VStack(spacing: 18) {
                ZStack {
                    Circle()
                        .fill(themeColor.opacity(0.16))
                        .frame(width: 96, height: 96)
                    
                    Circle()
                        .stroke(themeColor.opacity(0.35), lineWidth: 1)
                        .frame(width: 96, height: 96)
                    
                    Image(systemName: "book.pages.fill")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundStyle(LinearGradient.primaryGradient)
                        .rotationEffect(.degrees(animateIcon ? 8 : -8))
                        .scaleEffect(animateIcon ? 1.08 : 0.92)
                        .animation(
                            .easeInOut(duration: 1.2)
                            .repeatForever(autoreverses: true),
                            value: animateIcon
                        )
                }
                
                VStack(spacing: 6) {
                    Text("进入记录")
                        .font(.headline.weight(.semibold))
                        .foregroundColor(.textPrimary)
                    
                    Text("整理你的心绪...")
                        .font(.footnote)
                        .foregroundColor(.textSecondary)
                }
                
                LoadingDotsView(color: themeColor)
                    .padding(.top, 4)
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 26)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(Color.backgroundCard.opacity(0.96))
                    .overlay(
                        RoundedRectangle(cornerRadius: 28)
                            .stroke(themeColor.opacity(0.18), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.12), radius: 24, x: 0, y: 12)
            )
        }
        .onAppear {
            animateIcon = true
            glowPulse = true
        }
        .animation(
            .easeInOut(duration: 2.0)
            .repeatForever(autoreverses: true),
            value: glowPulse
        )
    }
}

private struct LoadingDotsView: View {
    let color: Color
    @State private var animate = false
    
    var body: some View {
        HStack(spacing: 10) {
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .fill(color)
                    .frame(width: 8, height: 8)
                    .scaleEffect(animate ? 1.0 : 0.4)
                    .opacity(animate ? 1.0 : 0.35)
                    .animation(
                        .easeInOut(duration: 0.6)
                        .repeatForever(autoreverses: true)
                        .delay(Double(index) * 0.18),
                        value: animate
                    )
            }
        }
        .onAppear {
            animate = true
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState())
}
