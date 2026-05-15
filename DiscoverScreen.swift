//
//  DiscoverScreen.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import SwiftUI
import UIKit

struct DiscoverScreen: View {
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var favorites: FavoritesStore
    @StateObject private var viewModel: FeedViewModel

    init(container: AppDependencyContainer) {
        _viewModel = StateObject(wrappedValue: FeedViewModel(network: container.network, language: container.language))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                TravelDiscoveryTheme.groupedBackground(for: colorScheme).ignoresSafeArea()
                if viewModel.isLoading && viewModel.items.isEmpty {
                    ProgressView(AppLanguage.localized("feed.loading"))
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            WanderScreenHeader(titleKey: "tab.discover")

                            LazyVStack(spacing: 16) {
                                ForEach(viewModel.items) { item in
                                    NavigationLink(value: item) {
                                        DiscoverCard(item: item, favorites: favorites)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                        .padding(.bottom, 100)
                    }
                    .scrollIndicators(.hidden)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: FeedItem.self) { item in
                TourDetailScreen(item: item)
            }
            .accessibilityIdentifier(AccessibilityId.discoverRoot)
            .onAppear { viewModel.load() }
            .refreshable { viewModel.load() }
        }
    }
}

private struct DiscoverCard: View {
    private static let imageHeight: CGFloat = 200

    let item: FeedItem
    @ObservedObject var favorites: FavoritesStore

    private var favoriteID: UUID {
        item.relatedPlaceIDs.first ?? item.id
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topTrailing) {
                discoverImage
                    .frame(maxWidth: .infinity)
                    .frame(height: Self.imageHeight)
                    .clipped()

                Button {
                    favorites.toggleFavorite(placeID: favoriteID)
                } label: {
                    Image(systemName: favorites.isFavorite(favoriteID) ? "heart.fill" : "heart")
                        .font(.body)
                        .foregroundStyle(favorites.isFavorite(favoriteID) ? .red : .white)
                        .padding(8)
                        .background(.black.opacity(0.28), in: Circle())
                }
                .buttonStyle(.plain)
                .padding(12)
            }
            .frame(height: Self.imageHeight)

            VStack(alignment: .leading, spacing: 8) {
                Text(item.title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                Text(item.caption)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                if let price = item.priceLine {
                    Text(price)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(TravelDiscoveryTheme.accent)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.systemBackground))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: TravelDiscoveryTheme.cardShadow, radius: 8, y: 4)
    }

    @ViewBuilder
    private var discoverImage: some View {
        if let asset = item.heroAssetName, UIImage(named: asset) != nil {
            Image(asset)
                .resizable()
                .scaledToFill()
        } else {
            ZStack {
                LinearGradient(
                    colors: [TravelDiscoveryTheme.accent.opacity(0.85), TravelDiscoveryTheme.accentWarm.opacity(0.75)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Image(systemName: item.systemImageName)
                    .font(.system(size: 44))
                    .foregroundStyle(.white.opacity(0.35))
            }
        }
    }
}
