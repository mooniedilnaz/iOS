//
//  AfishaEventDetailView.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import SwiftUI
import UIKit

struct AfishaEventDetailView: View {
    let poster: EventPoster
    @EnvironmentObject private var cart: CartStore
    @State private var showAddedAlert = false

    private let heroHeight: CGFloat = 220

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                detailHero

                VStack(alignment: .leading, spacing: 12) {
                    if let tag = poster.tag {
                        Text(tag)
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(.teal.opacity(0.15), in: Capsule())
                    }

                    Text(poster.title)
                        .font(.title2.bold())
                        .fixedSize(horizontal: false, vertical: true)

                    Text(poster.dateLine)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)

                    Text(poster.venueLine)
                        .font(.footnote)
                        .foregroundStyle(.secondary)

                    Text(poster.summary)
                        .font(.body)
                        .fixedSize(horizontal: false, vertical: true)

                    if let trailerURL = poster.trailerURL {
                        VStack(alignment: .leading, spacing: 10) {
                            Label(AppLanguage.localized("afisha.trailer"), systemImage: "play.rectangle.fill")
                                .font(.headline)
                            TrailerPlayerView(url: trailerURL)
                        }
                    }

                    if let price = poster.ticketPriceLine {
                        Text(price)
                            .font(.title3.weight(.semibold))
                    }

                    Button {
                        cart.addLine(
                            title: poster.title,
                            price: poster.ticketPriceLine ?? AppLanguage.localized("afisha.price.demo")
                        )
                        showAddedAlert = true
                    } label: {
                        Text(AppLanguage.localized("afisha.buy_ticket"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 4)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.black)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier(AccessibilityId.afishaEventDetail)
        .alert(AppLanguage.localized("cart.added_title"), isPresented: $showAddedAlert) {
            Button(AppLanguage.localized("common.done"), role: .cancel) {}
        } message: {
            Text(AppLanguage.localized("cart.added_message"))
        }
    }

    @ViewBuilder
    private var detailHero: some View {
        Group {
            if let url = poster.imageURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case let .success(image):
                        image.resizable().scaledToFill()
                    default:
                        heroPlaceholder
                    }
                }
            } else if let asset = poster.heroAssetName, UIImage(named: asset) != nil {
                Image(asset).resizable().scaledToFill()
            } else {
                heroPlaceholder
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: heroHeight)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var heroPlaceholder: some View {
        ZStack {
            LinearGradient(
                colors: [TravelDiscoveryTheme.accent.opacity(0.85), TravelDiscoveryTheme.accentWarm.opacity(0.75)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Image(systemName: poster.systemImageName)
                .font(.system(size: 48))
                .foregroundStyle(.white.opacity(0.35))
        }
    }
}
