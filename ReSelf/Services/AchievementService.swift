//
//  AchievementService.swift
//  ReSelf
//
//  Behavior achievement evaluation
//

import Foundation
import SwiftData

enum AchievementService {
    // MARK: - Public

    static func updateBehaviorAchievements(
        entries: [JournalEntry],
        relapses: [Relapse],
        currentStreak: Int,
        in context: ModelContext
    ) -> [AchievementType] {
        var unlocked: [AchievementType] = []

        // 首次日记
        if !entries.isEmpty {
            if updateProgress(for: .firstJournal, progress: 1.0, in: context) {
                unlocked.append(.firstJournal)
            }
        } else {
            _ = updateProgress(for: .firstJournal, progress: 0.0, in: context)
        }

        // 连续日记
        let journalStreak = journalStreakDays(from: entries)
        if updateProgress(for: .journalStreak7, progress: Double(journalStreak) / 7.0, in: context) {
            unlocked.append(.journalStreak7)
        }
        if updateProgress(for: .journalStreak30, progress: Double(journalStreak) / 30.0, in: context) {
            unlocked.append(.journalStreak30)
        }

        // 工具箱使用
        let usedToolbox = UserDefaults.standard.bool(forKey: StorageKeys.usedToolbox)
        if updateProgress(for: .usedToolbox, progress: usedToolbox ? 1.0 : 0.0, in: context) {
            unlocked.append(.usedToolbox)
        }

        // 呼吸训练次数
        let breathingCount = UserDefaults.standard.integer(forKey: StorageKeys.breathingCycleCount)
        if updateProgress(for: .breathingMaster, progress: Double(breathingCount) / 10.0, in: context) {
            unlocked.append(.breathingMaster)
        }

        // 诚实记录（复发次数）
        let relapseCount = relapses.count
        if updateProgress(for: .honestRecorder, progress: Double(relapseCount) / 5.0, in: context) {
            unlocked.append(.honestRecorder)
        }

        // 王者归来（有复发且再次坚持 30 天）
        if relapseCount > 0 {
            if updateProgress(for: .comebackKing, progress: Double(currentStreak) / 30.0, in: context) {
                unlocked.append(.comebackKing)
            }
        } else {
            _ = updateProgress(for: .comebackKing, progress: 0.0, in: context)
        }

        return unlocked
    }

    static func markToolboxUsed(in context: ModelContext) -> Bool {
        if !UserDefaults.standard.bool(forKey: StorageKeys.usedToolbox) {
            UserDefaults.standard.set(true, forKey: StorageKeys.usedToolbox)
        }
        return updateProgress(for: .usedToolbox, progress: 1.0, in: context)
    }

    static func incrementBreathingCycle(in context: ModelContext) -> Bool {
        let current = UserDefaults.standard.integer(forKey: StorageKeys.breathingCycleCount)
        let updated = current + 1
        UserDefaults.standard.set(updated, forKey: StorageKeys.breathingCycleCount)
        return updateProgress(for: .breathingMaster, progress: Double(updated) / 10.0, in: context)
    }

    static func updateAfterRelapse(relapseCount: Int, currentStreak: Int, in context: ModelContext) -> [AchievementType] {
        var unlocked: [AchievementType] = []

        if updateProgress(for: .honestRecorder, progress: Double(relapseCount) / 5.0, in: context) {
            unlocked.append(.honestRecorder)
        }

        if relapseCount > 0 {
            if updateProgress(for: .comebackKing, progress: Double(currentStreak) / 30.0, in: context) {
                unlocked.append(.comebackKing)
            }
        }

        return unlocked
    }

    static func updateAfterJournalSave(entries: [JournalEntry], in context: ModelContext) -> [AchievementType] {
        var unlocked: [AchievementType] = []

        if !entries.isEmpty {
            if updateProgress(for: .firstJournal, progress: 1.0, in: context) {
                unlocked.append(.firstJournal)
            }
        }

        let journalStreak = journalStreakDays(from: entries)
        if updateProgress(for: .journalStreak7, progress: Double(journalStreak) / 7.0, in: context) {
            unlocked.append(.journalStreak7)
        }
        if updateProgress(for: .journalStreak30, progress: Double(journalStreak) / 30.0, in: context) {
            unlocked.append(.journalStreak30)
        }

        return unlocked
    }

    // MARK: - Helpers

    private static func updateProgress(for type: AchievementType, progress: Double, in context: ModelContext) -> Bool {
        let achievement = getOrCreate(type, in: context)
        let wasUnlocked = achievement.isUnlocked
        achievement.updateProgress(progress)
        return !wasUnlocked && achievement.isUnlocked
    }

    private static func getOrCreate(_ type: AchievementType, in context: ModelContext) -> Achievement {
        if let existing = fetchAchievement(type, in: context) {
            return existing
        }
        let achievement = Achievement(type: type.rawValue)
        context.insert(achievement)
        return achievement
    }

    private static func fetchAchievement(_ type: AchievementType, in context: ModelContext) -> Achievement? {
        let rawValue = type.rawValue
        let descriptor = FetchDescriptor<Achievement>(predicate: #Predicate { $0.type == rawValue })
        return (try? context.fetch(descriptor))?.first
    }

    private static func journalStreakDays(from entries: [JournalEntry]) -> Int {
        let calendar = Calendar.current
        let daySet = Set(entries.map { calendar.startOfDay(for: $0.date) })
        var streak = 0
        var day = calendar.startOfDay(for: Date())
        while daySet.contains(day) {
            streak += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return streak
    }
}

private enum StorageKeys {
    static let usedToolbox = "usedToolbox"
    static let breathingCycleCount = "breathingCycleCount"
}
