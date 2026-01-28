//
//  SubscriptionManager.swift
//  ReSelf
//
//  StoreKit2 subscription manager
//

import Foundation
import StoreKit
import Combine

struct SubscriptionState {
    let isActive: Bool
    let expirationDate: Date?
    let productID: String?
}

@MainActor
final class SubscriptionManager: ObservableObject {
    @Published private(set) var products: [Product] = []
    @Published private(set) var state = SubscriptionState(isActive: false, expirationDate: nil, productID: nil)
    @Published var isLoading = false
    @Published var isFetchingProducts = false
    @Published var lastError: String?

    // TODO: 替换为 App Store Connect 实际产品 ID
    let productIDs: [String] = [
        "reself.vip.monthly",
        "reself.vip.yearly"
    ]

    private var updatesTask: Task<Void, Never>?

    init() {
        updatesTask = Task { await listenForTransactions() }
        Task { await refresh() }
    }

    deinit {
        updatesTask?.cancel()
    }

    func refresh() async {
        await loadProducts()
        await updateSubscriptionStatus()
    }

    func loadProducts() async {
        lastError = nil
        isFetchingProducts = true
        do {
            let products = try await Product.products(for: productIDs)
            self.products = products.sorted { $0.price < $1.price }
            if products.isEmpty {
                lastError = "未获取到订阅方案，请检查产品 ID 或 StoreKit 配置"
            }
        } catch {
            lastError = error.localizedDescription
        }
        isFetchingProducts = false
    }

    func purchase(_ product: Product) async {
        isLoading = true
        lastError = nil

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                guard case .verified(let transaction) = verification else {
                    lastError = "无法验证购买"
                    isLoading = false
                    return
                }
                await transaction.finish()
                await updateSubscriptionStatus()
            case .userCancelled:
                break
            case .pending:
                lastError = "购买处理中"
            @unknown default:
                break
            }
        } catch {
            lastError = error.localizedDescription
        }

        isLoading = false
    }

    func restore() async {
        await updateSubscriptionStatus()
    }

    func updateSubscriptionStatus() async {
        var latestExpiration: Date?
        var activeProductID: String?
        var isActive = false

        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }
            guard transaction.productType == .autoRenewable else { continue }
            guard transaction.revocationDate == nil else { continue }

            if let expiration = transaction.expirationDate {
                if expiration > Date() {
                    isActive = true
                }
                if latestExpiration == nil || expiration > latestExpiration! {
                    latestExpiration = expiration
                    activeProductID = transaction.productID
                }
            } else {
                isActive = true
                activeProductID = transaction.productID
            }
        }

        state = SubscriptionState(isActive: isActive, expirationDate: latestExpiration, productID: activeProductID)
    }

    private func listenForTransactions() async {
        for await result in Transaction.updates {
            guard case .verified(let transaction) = result else { continue }
            await transaction.finish()
            await updateSubscriptionStatus()
        }
    }
}
