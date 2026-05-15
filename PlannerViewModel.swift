//
//  PlannerViewModel.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import Combine
import Foundation

@MainActor
final class PlannerViewModel: ObservableObject {
    @Published var prompt = ""
    @Published private(set) var plan: ItineraryPlan?
    @Published private(set) var isLoading = false
    @Published var errorMessage: String?

    private let network: NetworkServiceProtocol
    private var cancellables = Set<AnyCancellable>()

    init(network: NetworkServiceProtocol, language: LanguageSettings) {
        self.network = network
        language.$languageTag
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.plan = nil
                self?.errorMessage = nil
            }
            .store(in: &cancellables)
    }

    func generate() {
        let text = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else {
            errorMessage = AppLanguage.localized("planner.error.empty")
            return
        }
        errorMessage = nil
        isLoading = true
        plan = nil

        network.generateItinerary(prompt: text)
            .delay(for: .milliseconds(700), scheduler: DispatchQueue.main)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure = completion {
                    self?.errorMessage = AppLanguage.localized("planner.error.failed")
                }
            } receiveValue: { [weak self] plan in
                self?.plan = plan
            }
            .store(in: &cancellables)
    }
}
