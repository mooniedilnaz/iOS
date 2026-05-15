//
//  TourDetailView.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import SwiftUI
import UIKit

struct TourDetailScreen: View {
    let item: FeedItem
    @EnvironmentObject private var cart: CartStore
    @State private var showAddedAlert = false

    private let heroHeight: CGFloat = 220

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                detailHero

                VStack(alignment: .leading, spacing: 12) {
                    Text(item.title)
                        .font(.title2.bold())
                        .fixedSize(horizontal: false, vertical: true)

                    if let rating = item.ratingLine {
                        Label(rating, systemImage: "star.fill")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.orange)
                    }

                    if let duration = item.durationLine {
                        Label(duration, systemImage: "clock")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Text(item.detailDescription ?? item.caption)
                        .font(.body)
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)

                    if let price = item.priceLine {
                        Text(price)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(TravelDiscoveryTheme.accent)

                        Button {
                            cart.addLine(title: item.title, price: price)
                            showAddedAlert = true
                        } label: {
                            Text(AppLanguage.localized("detail.add_cart"))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 4)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(TravelDiscoveryTheme.accent)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .navigationBarTitleDisplayMode(.inline)
        .alert(AppLanguage.localized("cart.added_title"), isPresented: $showAddedAlert) {
            Button(AppLanguage.localized("common.done"), role: .cancel) {}
        } message: {
            Text(AppLanguage.localized("cart.added_message"))
        }
    }

    @ViewBuilder
    private var detailHero: some View {
        Group {
            if let asset = item.heroAssetName, UIImage(named: asset) != nil {
                Image(asset).resizable().scaledToFill()
            } else {
                ZStack {
                    LinearGradient(
                        colors: [TravelDiscoveryTheme.accent.opacity(0.85), TravelDiscoveryTheme.accentWarm.opacity(0.75)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    Image(systemName: item.systemImageName)
                        .font(.system(size: 48))
                        .foregroundStyle(.white.opacity(0.35))
                }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: heroHeight)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
