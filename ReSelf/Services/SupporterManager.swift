//
//  SupporterManager.swift
//  ReSelf
//
//  Supporter / Tip purchase manager
//

import Foundation
import StoreKit
import Combine

@MainActor
final class SupporterManager: ObservableObject {
    @Published private(set) var product: Product?
    @Published var isLoading = false
    @Published var lastError: String?
    @Published var lastPurchaseMessage: String?

    private let productID = "founder_supporter"

    func loadProduct() async {
        guard product == nil else { return }
        isLoading = true
        lastError = nil
        do {
            let products = try await Product.products(for: [productID])
            product = products.first
            if product == nil {
                lastError = "未找到打赏商品"
            }
        } catch {
            lastError = error.localizedDescription
        }
        isLoading = false
    }

    func purchase() async {
        guard let product else {
            await loadProduct()
            return
        }
        isLoading = true
        lastError = nil
        lastPurchaseMessage = nil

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
                lastPurchaseMessage = "感谢支持！"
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
}
