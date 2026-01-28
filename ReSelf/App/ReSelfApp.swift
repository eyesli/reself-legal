//
//  ReSelfApp.swift
//  ReSelf
//
//  自律成长助手 - 应用入口
//

import SwiftUI
import SwiftData
import UIKit

@main
struct ReSelfApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var subscriptionManager = SubscriptionManager()
    @State private var isUnlocked = false
    @State private var showOnboarding = false
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Streak.self,
            Relapse.self,
            Achievement.self,
            JournalEntry.self,
            UserSettings.self
        ])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("无法创建 ModelContainer: \(error)")
        }
    }()
    
    var body: some Scene {
        WindowGroup {
            Group {
                if !isUnlocked && appState.isBiometricEnabled {
                    LockScreenView(isUnlocked: $isUnlocked)
                } else if showOnboarding {
                    OnboardingView(showOnboarding: $showOnboarding)
                } else {
                    ContentView()
                        .environmentObject(appState)
                        .environmentObject(subscriptionManager)
                }
            }
            .onAppear {
                checkFirstLaunch()
                if !appState.isBiometricEnabled {
                    isUnlocked = true
                }
            }
        }
        .modelContainer(sharedModelContainer)
    }
    
    private func checkFirstLaunch() {
        let hasLaunchedBefore = UserDefaults.standard.bool(forKey: "hasLaunchedBefore")
        if !hasLaunchedBefore {
            showOnboarding = true
            UserDefaults.standard.set(true, forKey: "hasLaunchedBefore")
        }
    }

}
