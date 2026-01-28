//
//  AdvancedStatsView.swift
//  ReSelf
//
//  高级统计（VIP）
//

import SwiftUI
import SwiftData

struct AdvancedStatsView: View {
    @EnvironmentObject var appState: AppState
    @Query(sort: \JournalEntry.date, order: .reverse) private var journalEntries: [JournalEntry]
    @Query(sort: \Relapse.date, order: .reverse) private var relapses: [Relapse]

    private var totalRelapses: Int { relapses.count }
    private var totalJournalEntries: Int { journalEntries.count }

    private var averageRegret: Double {
        guard !relapses.isEmpty else { return 0 }
        return Double(relapses.reduce(0) { $0 + $1.regretLevel }) / Double(relapses.count)
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 16) {
                StatCard(title: "连续天数", value: "\(appState.currentStreak)", subtitle: "历史最佳 \(appState.bestStreak) 天")
                StatCard(title: "复发次数", value: "\(totalRelapses)", subtitle: "平均后悔指数 \(String(format: "%.1f", averageRegret))")
                StatCard(title: "日记总数", value: "\(totalJournalEntries)", subtitle: "持续记录见证成长")
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .background(Color.backgroundDark)
        .navigationTitle("高级统计")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct StatCard: View {
    let title: String
    let value: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(.textSecondary)

            Text(value)
                .font(.title2.weight(.semibold))
                .foregroundColor(.textPrimary)

            Text(subtitle)
                .font(.caption)
                .foregroundColor(.textMuted)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.backgroundCard)
        )
        .shadow(color: Color.black.opacity(0.05), radius: 12, x: 0, y: 8)
    }
}

#Preview {
    NavigationStack {
        AdvancedStatsView()
            .environmentObject(AppState())
    }
}
