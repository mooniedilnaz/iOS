//
//  FeedViewModel.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import Combine
import Foundation

@MainActor
final class FeedViewModel: ObservableObject {
    @Published private(set) var items: [FeedItem] = []
    @Published private(set) var isLoading = false
    @Published var errorMessage: String?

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
        errorMessage = nil
        network.fetchFeed()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure = completion {
                    self?.errorMessage = AppLanguage.localized("feed.error")
                }
            } receiveValue: { [weak self] items in
                self?.items = items
            }
            .store(in: &cancellables)
    }
}
