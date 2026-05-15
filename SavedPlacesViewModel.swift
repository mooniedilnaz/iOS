//
//  SavedPlacesViewModel.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import Combine
import Foundation

@MainActor
final class SavedPlacesViewModel: ObservableObject {
    @Published private(set) var allPlaces: [Place] = []
    @Published private(set) var isLoading = false

    private let network: NetworkServiceProtocol
    private var cancellables = Set<AnyCancellable>()

    init(network: NetworkServiceProtocol, language: LanguageSettings) {
        self.network = network
        language.$languageTag
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.load() }
            .store(in: &cancellables)
    }

    func load() {
        isLoading = true
        network.fetchNearbyPlaces()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.isLoading = false
            } receiveValue: { [weak self] places in
                self?.allPlaces = places
                self?.isLoading = false
            }
            .store(in: &cancellables)
    }

    func saved(from favorites: FavoritesStore) -> [Place] {
        allPlaces.filter { favorites.isFavorite($0.id) }
    }
}
