//
//  LoginViewModel.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import Combine
import Foundation

@MainActor
final class LoginViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published private(set) var isLoading = false
    @Published var errorMessage: String?

    private let network: NetworkServiceProtocol
    private let session: UserSessionProtocol
    private var cancellables = Set<AnyCancellable>()

    init(network: NetworkServiceProtocol, session: UserSessionProtocol) {
        self.network = network
        self.session = session
    }

    func login() {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedEmail.isEmpty, password.count >= 4 else {
            errorMessage = AppLanguage.localized("login.error.validation")
            return
        }
        errorMessage = nil
        isLoading = true
        network.login(email: trimmedEmail, password: password)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure = completion {
                    self?.errorMessage = AppLanguage.localized("login.error.failed")
                }
            } receiveValue: { [weak self] profile in
                self?.session.signIn(profile)
            }
            .store(in: &cancellables)
    }
}
