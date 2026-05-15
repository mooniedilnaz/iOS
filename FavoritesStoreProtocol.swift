//
//  FavoritesStoreProtocol.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import Foundation

protocol FavoritesStoreProtocol: AnyObject {
    var favoriteIDs: Set<UUID> { get }
    func isFavorite(_ placeID: UUID) -> Bool
    func toggleFavorite(placeID: UUID)
}
