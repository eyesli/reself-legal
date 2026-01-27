//
//  NotificationsView.swift
//  ReSelf
//
//  消息通知页面
//

import SwiftUI

struct NotificationsView: View {
    @EnvironmentObject var appState: AppState
    @State private var items: [NotificationItem] = NotificationItem.samples

    private var unreadCount: Int {
        items.filter(\.isUnread).count
    }
    
    var body: some View {
        List {
            Section {
                ForEach(items) { item in
                    NotificationRow(item: item, themeColor: appState.themeColor.color)
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }
            } header: {
                Text("最近更新")
                    .foregroundColor(.textSecondary)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Color.backgroundDark)
        .navigationTitle("消息通知")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("全部已读") {
                    markAllAsRead()
                }
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.textPrimary)
                .disabled(unreadCount == 0)
            }
        }
        .onAppear {
            syncUnreadCount()
        }
    }

    private func syncUnreadCount() {
        appState.syncUnreadNotificationCount(unreadCount)
    }

    private func markAllAsRead() {
        withAnimation(.easeInOut(duration: 0.2)) {
            items = items.map { item in
                var updated = item
                updated.isUnread = false
                return updated
            }
        }
        HapticService.shared.success()
        syncUnreadCount()
    }
}

// MARK: - Row

private struct NotificationRow: View {
    let item: NotificationItem
    let themeColor: Color
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(item.tint.opacity(0.18))
                    .frame(width: 42, height: 42)
                
                Image(systemName: item.icon)
                    .font(.headline)
                    .foregroundColor(item.tint)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Text(item.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.textPrimary)
                    
                    if item.isUnread {
                        Circle()
                            .fill(themeColor)
                            .frame(width: 6, height: 6)
                    }
                }
                
                Text(item.message)
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                
                Text(item.time)
                    .font(.caption)
                    .foregroundColor(.textMuted)
            }
            
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.backgroundCard)
        )
        .shadow(color: Color.black.opacity(0.06), radius: 14, x: 0, y: 8)
    }
}

// MARK: - Model

private struct NotificationItem: Identifiable {
    let id = UUID()
    let title: String
    let message: String
    let time: String
    let icon: String
    let tint: Color
    var isUnread: Bool
}

private extension NotificationItem {
    static let samples: [NotificationItem] = [
        NotificationItem(
            title: "今日提醒",
            message: "写一句反思，给今天一个收尾。",
            time: "刚刚",
            icon: "sparkles",
            tint: .primaryCyan,
            isUnread: true
        ),
        NotificationItem(
            title: "连续记录",
            message: "你已经坚持 7 天了，继续保持！",
            time: "今天 21:00",
            icon: "flame.fill",
            tint: .warning,
            isUnread: true
        ),
        NotificationItem(
            title: "阶段成就",
            message: "成长树进入新阶段，去看看你的变化。",
            time: "昨天",
            icon: "leaf.fill",
            tint: .success,
            isUnread: false
        )
    ]
}

#Preview {
    NavigationStack {
        NotificationsView()
            .environmentObject(AppState())
    }
}
