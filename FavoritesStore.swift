//
//  FavoritesStore.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import Combine
import Foundation

@MainActor
final class FavoritesStore: ObservableObject, FavoritesStoreProtocol {
    private let storageKey = "wandermap.favoritePlaceIDs"

    @Published private(set) var favoriteIDs: Set<UUID> = []

    init() {
        favoriteIDs = Self.read()
    }

    func isFavorite(_ placeID: UUID) -> Bool {
        favoriteIDs.contains(placeID)
    }

    func toggleFavorite(placeID: UUID) {
        if favoriteIDs.contains(placeID) {
            favoriteIDs.remove(placeID)
        } else {
            favoriteIDs.insert(placeID)
        }
        persist()
    }

    private static func read() -> Set<UUID> {
        let raw = UserDefaults.standard.stringArray(forKey: "wandermap.favoritePlaceIDs") ?? []
        return Set(raw.compactMap(UUID.init(uuidString:)))
    }

    private func persist() {
        UserDefaults.standard.set(favoriteIDs.map(\.uuidString), forKey: storageKey)
    }
}
