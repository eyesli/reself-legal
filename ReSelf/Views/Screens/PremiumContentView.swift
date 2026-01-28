//
//  PremiumContentView.swift
//  ReSelf
//
//  专业指导内容
//

import SwiftUI

struct PremiumContentView: View {
    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 16) {
                SectionHeader(title: "专业指导内容", subtitle: "精选课程与主题内容")

                ContentCard(title: "7 天稳态计划", subtitle: "建立基础节奏与每日反思")
                ContentCard(title: "识别触发因素", subtitle: "学习如何在关键时刻稳定情绪")
                ContentCard(title: "复发后重建", subtitle: "从挫折中恢复，重回正轨")
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .background(Color.backgroundDark)
        .navigationTitle("专业指导")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct SectionHeader: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.title2.weight(.semibold))
                .foregroundColor(.textPrimary)

            Text(subtitle)
                .font(.caption)
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct ContentCard: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(.textPrimary)

            Text(subtitle)
                .font(.caption)
                .foregroundColor(.textSecondary)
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
        PremiumContentView()
    }
}
