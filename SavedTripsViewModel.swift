//
//  SavedTripsViewModel.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import Combine
import Foundation

@MainActor
final class SavedTripsViewModel: ObservableObject {
    @Published private(set) var trips: [Trip] = []

    private let store: SavedTripsStoreProtocol
    private var cancellables = Set<AnyCancellable>()

    init(store: SavedTripsStoreProtocol) {
        self.store = store
        if let observable = store as? SavedTripsStore {
            observable.$trips
                .receive(on: DispatchQueue.main)
                .assign(to: &$trips)
        } else {
            trips = store.trips
        }
    }
}
