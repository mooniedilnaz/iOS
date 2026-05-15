//
//  PlaceDetailSheet.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import SwiftUI

struct PlaceDetailSheet: View {
    let place: Place
    @EnvironmentObject private var favorites: FavoritesStore
    @EnvironmentObject private var cart: CartStore
    @Environment(\.dismiss) private var dismiss
    @State private var showAddedAlert = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    CardHeroImage(
                        assetName: place.heroAssetName,
                        systemImageName: place.category.systemImageName,
                        height: 200,
                        cornerRadius: 16
                    )

                    Text(place.name).font(.title2.bold())
                    Text(place.detail).font(.body)

                    LabeledContent(AppLanguage.localized("place.category"), value: place.category.rawValue.capitalized)
                    LabeledContent(AppLanguage.localized("place.city"), value: place.city)
                    LabeledContent(AppLanguage.localized("place.price"), value: place.demoPriceLine)

                    Button {
                        favorites.toggleFavorite(placeID: place.id)
                    } label: {
                        Label(
                            favorites.isFavorite(place.id)
                                ? AppLanguage.localized("place.unsave")
                                : AppLanguage.localized("place.save"),
                            systemImage: favorites.isFavorite(place.id) ? "heart.slash" : "heart"
                        )
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)

                    Button {
                        cart.addLine(title: place.name, price: place.demoPriceLine)
                        showAddedAlert = true
                    } label: {
                        Text(AppLanguage.localized("detail.add_cart"))
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(TravelDiscoveryTheme.accent)
                }
                .padding(20)
            }
            .navigationTitle(place.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppLanguage.localized("common.done")) { dismiss() }
                }
            }
            .alert(AppLanguage.localized("cart.added_title"), isPresented: $showAddedAlert) {
                Button(AppLanguage.localized("common.done"), role: .cancel) {}
            } message: {
                Text(AppLanguage.localized("cart.added_message"))
            }
        }
    }
}
