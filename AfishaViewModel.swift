//
//  AfishaViewModel.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import Combine
import Foundation

@MainActor
final class AfishaViewModel: ObservableObject {
    @Published private(set) var allPosters: [EventPoster] = []
    @Published private(set) var isLoading = false
    @Published var categoryFilter: AfishaFilter = .all

    var posters: [EventPoster] {
        allPosters.filter { categoryFilter.matches($0.kind) }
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
        network.fetchAfisha()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.isLoading = false } receiveValue: { [weak self] posters in
                self?.allPosters = posters
            }
            .store(in: &cancellables)
    }
}
