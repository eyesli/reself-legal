//
//  Constants.swift
//  ReSelf
//
//  应用常量定义
//

import Foundation

struct Constants {
    // MARK: - App Info
    
    static let appName = "ReSelf"
    static let appVersion = "1.0.0"
    static let appBuildNumber = "1"
    
    // MARK: - URLs
    
    static let privacyPolicyURL = "https://example.com/privacy"
    static let termsOfServiceURL = "https://example.com/terms"
    static let supportURL = "https://example.com/support"
    
    // MARK: - Storage Keys
    
    struct StorageKeys {
        static let hasLaunchedBefore = "hasLaunchedBefore"
        static let isBiometricEnabled = "isBiometricEnabled"
        static let appIconStyle = "appIconStyle"
        static let dailyReminderTime = "dailyReminderTime"
        static let isDailyReminderEnabled = "isDailyReminderEnabled"
        static let themeColor = "themeColor"
        static let streakStartDate = "streakStartDate"
        static let bestStreak = "bestStreak"
        static let userGoal = "userGoal"
        static let whyImportant = "whyImportant"
        static let idealLife = "idealLife"
        static let emergencyContact = "emergencyContact"
    }
    
    // MARK: - Milestone Days
    
    static let milestoneDays = [1, 3, 7, 14, 30, 60, 90, 180, 365]
    
    // MARK: - Animation Durations
    
    struct Animation {
        static let short: Double = 0.2
        static let medium: Double = 0.3
        static let long: Double = 0.5
    }
    
    // MARK: - Breathing Exercise
    
    struct Breathing {
        static let inhaleSeconds = 4
        static let holdSeconds = 7
        static let exhaleSeconds = 8
    }
    
    // MARK: - Limits
    
    struct Limits {
        static let maxJournalLength = 5000
        static let maxNotesLength = 1000
        static let maxGoalLength = 500
    }
}
