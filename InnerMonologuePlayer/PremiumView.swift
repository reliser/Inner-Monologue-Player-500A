//
//  PremiumView.swift
//  InnerMonologuePlayer
//
//  Created by Claude on 10/11/25.
//
//  MARK: - Premium View (Commented Out)
//  Uncomment this file to enable the premium purchase screen.

/*
import SwiftUI

struct PremiumView: View {
    @StateObject private var iapManager = IAPManager.shared
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            // Premium gradient background
            LinearGradient(
                colors: [
                    Color(hex: "667eea"),
                    Color(hex: "764ba2"),
                    Color(hex: "f093fb")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 32) {
                    // Header
                    VStack(spacing: 16) {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.yellow)
                            .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)

                        Text("Upgrade to Premium")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.white)

                        Text("Unlock advanced features")
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.9))
                    }
                    .padding(.top, 40)

                    // Features
                    VStack(spacing: 20) {
                        PremiumFeatureCard(
                            icon: "waveform.circle.fill",
                            title: "Advanced Voice Control",
                            description: "Fine-tune volume levels and add pre-delays before playback starts for the perfect listening experience.",
                            color: Color(hex: "4facfe")
                        )

                        PremiumFeatureCard(
                            icon: "paintbrush.fill",
                            title: "Beautiful Themes",
                            description: "Choose from 5 stunning themes (Midnight, Sunset, Forest, Ocean) or create your own custom theme with any colors you like.",
                            color: Color(hex: "ffeaa7")
                        )
                    }
                    .padding(.horizontal, 20)

                    // Price
                    if let product = iapManager.products.first {
                        VStack(spacing: 16) {
                            Text("Lifetime Access")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)

                            Text(product.displayPrice)
                                .font(.system(size: 48, weight: .bold))
                                .foregroundColor(.white)

                            Text("One-time purchase • No subscription")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.8))
                        }
                        .padding(.vertical, 24)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.white.opacity(0.2))
                                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                        )
                        .padding(.horizontal, 20)
                    }

                    // Purchase button
                    Button(action: {
                        Task {
                            await iapManager.purchase()
                        }
                    }) {
                        HStack {
                            Image(systemName: "cart.fill")
                            Text("Purchase Premium")
                                .fontWeight(.bold)
                        }
                        .font(.headline)
                        .foregroundColor(Color(hex: "667eea"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.white)
                                .shadow(color: .black.opacity(0.2), radius: 15, x: 0, y: 8)
                        )
                    }
                    .padding(.horizontal, 20)

                    // Restore button
                    Button(action: {
                        Task {
                            await iapManager.restorePurchases()
                        }
                    }) {
                        Text("Restore Purchases")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.white.opacity(0.9))
                            .underline()
                    }
                    .padding(.bottom, 40)

                    // Error message
                    if let error = iapManager.purchaseError {
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.red)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(.white)
                            )
                            .padding(.horizontal, 20)
                    }
                }
            }

            // Close button
            VStack {
                HStack {
                    Spacer()
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.white.opacity(0.9))
                            .padding(20)
                    }
                }
                Spacer()
            }
        }
    }
}

// MARK: - Premium Feature Card
struct PremiumFeatureCard: View {
    let icon: String
    let title: String
    let description: String
    let color: Color

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundColor(color)
                .frame(width: 50, height: 50)
                .background(
                    Circle()
                        .fill(.white.opacity(0.3))
                )

            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.white.opacity(0.2))
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
    }
}

#Preview {
    PremiumView()
}
*/
