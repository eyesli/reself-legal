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
                }
            }
            .onAppear {
                checkFirstLaunch()
                if !appState.isBiometricEnabled {
                    isUnlocked = true
                }
                configureSegmentedControlAppearance(themeColor: appState.themeColor.color)
            }
            .onChange(of: appState.themeColor) { newValue in
                configureSegmentedControlAppearance(themeColor: newValue.color)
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

    private func configureSegmentedControlAppearance(themeColor: Color) {
        let appearance = UISegmentedControl.appearance()
        let normalColor = UIColor(Color.backgroundSecondary)
        let selectedColor = UIColor(themeColor)
        let clearDivider = UIImage()

        appearance.backgroundColor = normalColor
        appearance.selectedSegmentTintColor = selectedColor
        appearance.setBackgroundImage(.pixel(of: normalColor), for: .normal, barMetrics: .default)
        appearance.setBackgroundImage(.pixel(of: selectedColor), for: .selected, barMetrics: .default)
        appearance.setBackgroundImage(.pixel(of: selectedColor), for: .highlighted, barMetrics: .default)
        appearance.setDividerImage(
            clearDivider,
            forLeftSegmentState: .normal,
            rightSegmentState: .normal,
            barMetrics: .default
        )
        appearance.setDividerImage(
            clearDivider,
            forLeftSegmentState: .selected,
            rightSegmentState: .normal,
            barMetrics: .default
        )
        appearance.setDividerImage(
            clearDivider,
            forLeftSegmentState: .normal,
            rightSegmentState: .selected,
            barMetrics: .default
        )

        let normalAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor(Color.textSecondary),
            .font: UIFont.systemFont(ofSize: 13, weight: .semibold)
        ]
        let selectedAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor(Color.inkDark),
            .font: UIFont.systemFont(ofSize: 13, weight: .semibold)
        ]

        appearance.setTitleTextAttributes(normalAttributes, for: .normal)
        appearance.setTitleTextAttributes(selectedAttributes, for: .selected)
        appearance.layer.cornerRadius = 14
        appearance.layer.masksToBounds = true
    }
}

private extension UIImage {
    static func pixel(of color: UIColor) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2))
        return renderer.image { context in
            color.setFill()
            context.fill(CGRect(origin: .zero, size: CGSize(width: 2, height: 2)))
        }
        .resizableImage(withCapInsets: .zero, resizingMode: .stretch)
    }
}
