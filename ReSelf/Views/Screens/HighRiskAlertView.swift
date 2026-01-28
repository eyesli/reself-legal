//
//  HighRiskAlertView.swift
//  ReSelf
//
//  高风险时期分析提醒（VIP）
//

import SwiftUI

struct HighRiskAlertView: View {
    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 16) {
                RiskHeroCard()

                RiskInfoCard(
                    title: "你的高风险时段",
                    subtitle: "根据最近 30 天的记录与情绪变化生成"
                )

                RiskInfoCard(
                    title: "提醒建议",
                    subtitle: "识别触发因素并提前设置提醒"
                )
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .background(Color.backgroundDark)
        .navigationTitle("高风险提醒")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct RiskHeroCard: View {
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.warning.opacity(0.18))
                    .frame(width: 56, height: 56)

                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.warning)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("高风险分析已开启")
                    .font(.headline.weight(.semibold))
                    .foregroundColor(.textPrimary)

                Text("当系统检测到风险时，会及时提醒你")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }

            Spacer()
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.backgroundCard)
        )
        .shadow(color: Color.black.opacity(0.06), radius: 16, x: 0, y: 10)
    }
}

private struct RiskInfoCard: View {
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
        HighRiskAlertView()
    }
}
