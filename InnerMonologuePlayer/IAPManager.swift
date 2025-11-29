//
//  IAPManager.swift
//  InnerMonologuePlayer
//
//  Created by Claude on 10/11/25.
//
//  MARK: - In-App Purchase Manager (Commented Out)
//  Uncomment this file to enable premium features and IAP functionality.

/*
import Foundation
import StoreKit

@MainActor
class IAPManager: NSObject, ObservableObject {
    static let shared = IAPManager()

    @Published var isPremium: Bool = false
    @Published var products: [Product] = []
    @Published var purchaseError: String?

    private let productID = "com.innermonologue.premium.lifetime"

    override init() {
        super.init()
        loadPurchaseState()
        Task {
            await loadProducts()
            await updatePurchasedProducts()
        }
    }

    // MARK: - Load Products
    func loadProducts() async {
        do {
            let products = try await Product.products(for: [productID])
            self.products = products
        } catch {
            print("Failed to load products: \(error)")
        }
    }

    // MARK: - Purchase
    func purchase() async {
        guard let product = products.first else {
            purchaseError = "Product not available"
            return
        }

        do {
            let result = try await product.purchase()

            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                await transaction.finish()
                await updatePurchasedProducts()
                isPremium = true
                savePurchaseState()

            case .userCancelled:
                purchaseError = "Purchase cancelled"

            case .pending:
                purchaseError = "Purchase pending"

            @unknown default:
                purchaseError = "Unknown error"
            }
        } catch {
            purchaseError = "Purchase failed: \(error.localizedDescription)"
        }
    }

    // MARK: - Restore Purchases
    func restorePurchases() async {
        do {
            try await AppStore.sync()
            await updatePurchasedProducts()
        } catch {
            purchaseError = "Restore failed: \(error.localizedDescription)"
        }
    }

    // MARK: - Check Purchased Products
    private func updatePurchasedProducts() async {
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else {
                continue
            }

            if transaction.productID == productID {
                isPremium = true
                savePurchaseState()
            }
        }
    }

    // MARK: - Verification
    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw IAPError.verificationFailed
        case .verified(let safe):
            return safe
        }
    }

    // MARK: - Persistence
    private func savePurchaseState() {
        UserDefaults.standard.set(isPremium, forKey: "isPremium")
    }

    private func loadPurchaseState() {
        isPremium = UserDefaults.standard.bool(forKey: "isPremium")
    }
}

enum IAPError: Error {
    case verificationFailed
}
*/
