//
//  LoginView.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import SwiftUI

struct LoginScreen: View {
    @StateObject private var viewModel: LoginViewModel

    init(container: AppDependencyContainer) {
        _viewModel = StateObject(
            wrappedValue: LoginViewModel(network: container.network, session: container.session)
        )
    }

    var body: some View {
        Form {
            Section(AppLanguage.localized("login.section")) {
                TextField(AppLanguage.localized("login.email"), text: $viewModel.email)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    .accessibilityIdentifier(AccessibilityId.loginEmail)
                SecureField(AppLanguage.localized("login.password"), text: $viewModel.password)
                    .accessibilityIdentifier(AccessibilityId.loginPassword)
            }
            if let error = viewModel.errorMessage {
                Section {
                    Text(error).foregroundStyle(.red).font(.footnote)
                }
            }
            Section {
                Button {
                    viewModel.login()
                } label: {
                    if viewModel.isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                    } else {
                        Text(AppLanguage.localized("login.submit"))
                            .frame(maxWidth: .infinity)
                    }
                }
                .disabled(viewModel.isLoading)
                .accessibilityIdentifier(AccessibilityId.loginButton)
            }
        }
        .navigationTitle(AppLanguage.localized("login.title"))
    }
}
