//
//  VIPSubscriptionView.swift
//  ReSelf
//
//  VIP 订阅与付费墙
//

import SwiftUI
import StoreKit
import UIKit

struct VIPSubscriptionView: View {
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @Environment(\.dismiss) private var dismiss

    var showsCloseButton: Bool = false

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 18) {
                header
                benefits
                productList
                restoreSection
                legalSection
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .background(Color.backgroundDark)
        .navigationTitle("VIP 订阅")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if showsCloseButton {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                }
            }
        }
        .task {
            await subscriptionManager.refresh()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("ReSelf VIP")
                        .font(.title2.weight(.semibold))
                        .foregroundColor(.textPrimary)

                    Text(subscriptionStatusText)
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)
                }

                Spacer()

                ZStack {
                    Circle()
                        .fill(LinearGradient.goldGradient.opacity(0.18))
                        .frame(width: 48, height: 48)

                    Image(systemName: "crown.fill")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(LinearGradient.goldGradient)
                }
            }

            Text("解锁云同步、高风险提醒与专业指导内容，让坚持更有方向。")
                .font(.caption)
                .foregroundColor(.textMuted)

            statusPill
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 26)
                .fill(Color.backgroundCard)
                .overlay(
                    RoundedRectangle(cornerRadius: 26)
                        .fill(LinearGradient.goldGradient.opacity(0.12))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 26)
                        .stroke(Color.white.opacity(0.06), lineWidth: 1)
                )
        )
        .shadow(color: Color.black.opacity(0.06), radius: 16, x: 0, y: 10)
    }

    private var benefits: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("VIP 权益")
                .font(.headline.weight(.semibold))
                .foregroundColor(.textPrimary)

            VStack(spacing: 12) {
                BenefitRow(icon: "icloud.fill", title: "云同步", subtitle: "多设备同步日记与复发记录", tint: .primaryAmber)
                BenefitRow(icon: "exclamationmark.triangle.fill", title: "高风险提醒", subtitle: "风险时段分析与主动提醒", tint: .primaryAmber)
                BenefitRow(icon: "chart.line.uptrend.xyaxis", title: "高级统计", subtitle: "更长周期与更细维度趋势", tint: .primaryAmber)
                BenefitRow(icon: "sparkles", title: "专业指导", subtitle: "课程/内容持续更新", tint: .primaryAmber)
                BenefitRow(icon: "arrow.down.doc", title: "数据导出", subtitle: "支持 PDF / CSV 备份", tint: .primaryAmber)
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.backgroundCard)
        )
    }

    private var productList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("订阅方案")
                .font(.headline.weight(.semibold))
                .foregroundColor(.textPrimary)

            if subscriptionManager.products.isEmpty {
                VStack(spacing: 12) {
                    DefaultPlanCard()

                    if subscriptionManager.isFetchingProducts {
                        HStack(spacing: 12) {
                            ProgressView()
                            Text("正在加载订阅方案")
                                .font(.caption)
                                .foregroundColor(.textSecondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(Color.backgroundCard)
                        )
                    } else {
                        EmptyProductsCard(
                            message: subscriptionManager.lastError ?? "暂时无法获取订阅方案",
                            onRetry: {
                                Task { await subscriptionManager.refresh() }
                            }
                        )
                    }
                }
            } else {
                ForEach(subscriptionManager.products, id: \.id) { product in
                    ProductCard(
                        product: product,
                        isLoading: subscriptionManager.isLoading,
                        isFeatured: isFeaturedProduct(product),
                        onPurchase: {
                            Task { await subscriptionManager.purchase(product) }
                        }
                    )
                }
            }

            if let error = subscriptionManager.lastError {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.error)
            }
        }
    }

    private var restoreSection: some View {
        VStack(spacing: 12) {
            Button(action: {
                Task { await subscriptionManager.restore() }
            }) {
                Text("恢复购买")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.textPrimary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color.backgroundSecondary)
                    )
            }
            .buttonStyle(.plain)

            if subscriptionManager.state.isActive {
                Button(action: openManageSubscriptions) {
                    Text("管理订阅")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.primaryCyan)
                }
            }
        }
    }

    private var legalSection: some View {
        VStack(spacing: 8) {
            Text("订阅将自动续费，取消需在当前周期结束前 24 小时完成。")
                .font(.caption2)
                .foregroundColor(.textMuted)
                .multilineTextAlignment(.center)

            HStack(spacing: 12) {
                Link("隐私政策", destination: URL(string: "https://example.com/privacy")!)
                Link("使用条款", destination: URL(string: "https://example.com/terms")!)
            }
            .font(.caption2)
        }
        .padding(.top, 6)
    }

    private var subscriptionStatusText: String {
        if subscriptionManager.state.isActive {
            if let date = subscriptionManager.state.expirationDate {
                return "会员有效期至 \(date.formatted(date: .abbreviated, time: .omitted))"
            }
            return "会员已激活"
        }
        return "当前为免费用户"
    }

    private var statusPill: some View {
        HStack(spacing: 6) {
            Image(systemName: subscriptionManager.state.isActive ? "checkmark.circle.fill" : "lock.fill")
                .font(.caption)
                .foregroundColor(subscriptionManager.state.isActive ? .primaryAmber : .textMuted)

            Text(subscriptionManager.state.isActive ? "VIP 已解锁" : "升级解锁全部权益")
                .font(.caption2)
                .foregroundColor(.textSecondary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(Color.backgroundSecondary)
        )
    }

    private func isFeaturedProduct(_ product: Product) -> Bool {
        let id = product.id.lowercased()
        return id.contains("year") || id.contains("annual")
    }

    private func openManageSubscriptions() {
        guard let url = URL(string: "https://apps.apple.com/account/subscriptions") else { return }
        UIApplication.shared.open(url)
    }
}

private struct BenefitRow: View {
    let icon: String
    let title: String
    let subtitle: String
    var tint: Color = .primaryAmber

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(tint.opacity(0.18))
                    .frame(width: 38, height: 38)

                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(tint)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.textPrimary)

                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }

            Spacer()
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.backgroundSecondary.opacity(0.9))
        )
    }
}

private struct ProductCard: View {
    let product: Product
    let isLoading: Bool
    let isFeatured: Bool
    let onPurchase: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            subscribeButton
        }
        .padding(16)
        .background(cardBackground)
        .shadow(color: Color.black.opacity(isFeatured ? 0.12 : 0.05), radius: 16, x: 0, y: 10)
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(product.displayName)
                    .font(.headline)
                    .foregroundColor(.textPrimary)

                Text(product.description)
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(product.displayPrice)
                    .font(.headline.weight(.semibold))
                    .foregroundColor(.textPrimary)

                if isFeatured {
                    featuredBadge
                }
            }
        }
    }

    private var featuredBadge: some View {
        Text("最划算")
            .font(.caption2.weight(.semibold))
            .foregroundColor(.inkDark)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                Capsule()
                    .fill(LinearGradient.goldGradient)
            )
    }

    private var subscribeButton: some View {
        Button(action: onPurchase) {
            Text(isLoading ? "处理中..." : "立即订阅")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(isFeatured ? .inkDark : .textPrimary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(buttonBackground)
        }
        .buttonStyle(.plain)
        .disabled(isLoading)
    }

    @ViewBuilder
    private var buttonBackground: some View {
        if isFeatured {
            Capsule()
                .fill(LinearGradient.goldGradient)
        } else {
            Capsule()
                .fill(Color.backgroundSecondary)
        }
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(Color.backgroundCard)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(isFeatured ? Color.primaryAmber.opacity(0.55) : Color.white.opacity(0.06), lineWidth: 1)
            )
    }
}

private struct EmptyProductsCard: View {
    let message: String
    let onRetry: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("订阅方案未加载")
                .font(.headline)
                .foregroundColor(.textPrimary)

            Text(message)
                .font(.caption)
                .foregroundColor(.textSecondary)

            Button("重新加载", action: onRetry)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.primaryAmber)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.backgroundCard)
        )
    }
}

private struct DefaultPlanCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("年度订阅")
                        .font(.headline)
                        .foregroundColor(.textPrimary)

                    Text("默认方案 · 更划算")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }

                Spacer()

                Text("¥ -- / 年")
                    .font(.headline.weight(.semibold))
                    .foregroundColor(.textPrimary)
            }

            Button(action: {}) {
                Text("立即订阅")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.inkDark)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        Capsule()
                            .fill(LinearGradient.goldGradient)
                    )
            }
            .buttonStyle(.plain)
            .disabled(true)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.backgroundCard)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.primaryAmber.opacity(0.55), lineWidth: 1)
                )
        )
    }
}

#Preview {
    NavigationStack {
        VIPSubscriptionView()
            .environmentObject(SubscriptionManager())
    }
}
