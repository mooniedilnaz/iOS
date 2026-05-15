//
//  SavedPlacesScreen.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import SwiftUI
import UIKit

struct SavedPlacesScreen: View {
    @EnvironmentObject private var favorites: FavoritesStore
    @StateObject private var viewModel: SavedPlacesViewModel
    @State private var selectedPlace: Place?

    init(container: AppDependencyContainer) {
        _viewModel = StateObject(
            wrappedValue: SavedPlacesViewModel(network: container.network, language: container.language)
        )
    }

    private var savedPlaces: [Place] {
        viewModel.saved(from: favorites)
    }

    var body: some View {
        Group {
            if viewModel.isLoading && viewModel.allPlaces.isEmpty {
                ProgressView(AppLanguage.localized("saved.places.loading"))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if savedPlaces.isEmpty {
                ContentUnavailableView(
                    AppLanguage.localized("saved.places.empty_title"),
                    systemImage: "heart.slash",
                    description: Text(AppLanguage.localized("saved.places.empty_body"))
                )
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(savedPlaces) { place in
                            Button {
                                selectedPlace = place
                            } label: {
                                SavedPlaceRow(place: place)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 24)
                }
            }
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        .navigationTitle(AppLanguage.localized("profile.saved_places"))
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier(AccessibilityId.savedPlacesRoot)
        .onAppear { viewModel.load() }
        .sheet(item: $selectedPlace) { place in
            PlaceDetailSheet(place: place)
                .environmentObject(favorites)
        }
    }
}

private struct SavedPlaceRow: View {
    let place: Place

    private let thumbWidth: CGFloat = 76
    private let thumbHeight: CGFloat = 76

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            savedThumb

            VStack(alignment: .leading, spacing: 6) {
                Text(place.name)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)

                Text(place.demoPriceLine)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }

    @ViewBuilder
    private var savedThumb: some View {
        Group {
            if let asset = place.heroAssetName, UIImage(named: asset) != nil {
                Image(asset).resizable().scaledToFill()
            } else {
                ZStack {
                    LinearGradient(
                        colors: [TravelDiscoveryTheme.accent.opacity(0.85), TravelDiscoveryTheme.accentWarm.opacity(0.75)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    Image(systemName: place.category.systemImageName)
                        .font(.system(size: 24))
                        .foregroundStyle(.white.opacity(0.35))
                }
            }
        }
        .frame(width: thumbWidth, height: thumbHeight)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
