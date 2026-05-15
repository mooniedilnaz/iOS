//
//  ExploreView.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import CoreLocation
import SwiftUI

struct ExploreScreen: View {
    @EnvironmentObject private var userLocation: UserLocationService
    @EnvironmentObject private var favorites: FavoritesStore
    @StateObject private var viewModel: ExploreViewModel

    init(container: AppDependencyContainer) {
        _viewModel = StateObject(wrappedValue: ExploreViewModel(network: container.network, language: container.language))
    }

    private var distanceMap: [UUID: String] {
        Dictionary(uniqueKeysWithValues: viewModel.places.map { place in
            (
                place.id,
                DistanceFormatting.formattedNearAlmaty(
                    from: userLocation.lastCoordinate,
                    to: place
                )
            )
        })
    }

    private var mapCenter: CLLocationCoordinate2D {
        AlmatyGeography.mapCenter(userCoordinate: userLocation.lastCoordinate)
    }

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                VStack(spacing: 0) {
                    MapKitMapView(
                        places: viewModel.places,
                        mapCenter: mapCenter,
                        onSelect: { viewModel.selectedPlace = $0 }
                    )
                    .frame(height: max(240, proxy.size.height * AppLayout.mapHeightRatio))

                    priceFilterBar
                        .padding(.horizontal, AppLayout.edge)
                        .padding(.vertical, 10)
                        .background(Color(.systemGroupedBackground))

                    NearbyPlacesTableView(
                        places: viewModel.places,
                        distances: distanceMap,
                        onSelect: { viewModel.selectedPlace = $0 }
                    )
                }
            }
            .navigationTitle("tab.map")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        userLocation.requestWhenInUse()
                        userLocation.refreshLocation()
                    } label: {
                        Image(systemName: "location.fill")
                    }
                    .accessibilityIdentifier(AccessibilityId.mapMyLocation)
                }
            }
            .sheet(item: $viewModel.selectedPlace) { place in
                PlaceDetailSheet(place: place)
                    .environmentObject(favorites)
            }
            .accessibilityIdentifier(AccessibilityId.mapRoot)
            .onAppear {
                viewModel.load()
                userLocation.requestWhenInUse()
            }
        }
    }

    private var priceFilterBar: some View {
        WanderFilterChipRow {
            ForEach(MapPriceFilter.allCases) { filter in
                Button {
                    viewModel.priceFilter = filter
                } label: {
                    Text(AppLanguage.localized(filter.titleKey))
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(
                            viewModel.priceFilter == filter
                                ? TravelDiscoveryTheme.accent
                                : Color(.secondarySystemBackground),
                            in: Capsule()
                        )
                        .foregroundStyle(viewModel.priceFilter == filter ? .white : .primary)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("map.filter.\(filter.rawValue)")
            }
        }
    }
}
