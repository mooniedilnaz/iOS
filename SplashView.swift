//
//  SplashView.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import SwiftUI

struct SplashView: View {
    @EnvironmentObject private var container: AppDependencyContainer
    @State private var showLogin = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Image(systemName: "map.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(TravelDiscoveryTheme.accent)
                Text(AppLanguage.localized("app.name"))
                    .font(.largeTitle.bold())
                Text(AppLanguage.localized("splash.tagline"))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                Button(AppLanguage.localized("splash.continue")) {
                    showLogin = true
                }
                .buttonStyle(.borderedProminent)
                .tint(TravelDiscoveryTheme.accent)
                .accessibilityIdentifier("splash.continue")
            }
            .padding(32)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemGroupedBackground))
            .navigationDestination(isPresented: $showLogin) {
                LoginScreen(container: container)
            }
            .accessibilityIdentifier(AccessibilityId.splashRoot)
        }
    }
}
