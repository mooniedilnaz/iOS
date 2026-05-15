//
//  ExploreViewModel.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//


import Combine
import Foundation

@MainActor
final class ExploreViewModel: ObservableObject {
    @Published private(set) var allPlaces: [Place] = []
    @Published private(set) var isLoading = false
    @Published var selectedPlace: Place?
    @Published var priceFilter: MapPriceFilter = .all

    var places: [Place] {
        Self.filtered(allPlaces, by: priceFilter)
    }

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
            .sink { [weak self] _ in self?.isLoading = false } receiveValue: { [weak self] places in
                self?.allPlaces = places
            }
            .store(in: &cancellables)
    }

    private static func filtered(_ places: [Place], by filter: MapPriceFilter) -> [Place] {
        switch filter {
        case .all:
            return places
        case .free:
            return places.filter(\.pricing.isFreeEntry)
        case .under1000:
            return places.filter { !$0.pricing.isFreeEntry && $0.pricing.adultKZT <= 1_000 }
        case .under3000:
            return places.filter { $0.pricing.isFreeEntry || $0.pricing.adultKZT <= 3_000 }
        case .student:
            return places.filter {
                $0.pricing.isFreeEntry || $0.pricing.filterAmountKZT <= 1_000
            }
        }
    }
}
