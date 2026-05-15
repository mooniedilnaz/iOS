//
//  WanderMapApp.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import SwiftUI

@main
struct WanderMapApp: App {
    @StateObject private var container = AppDependencyContainer.makeDefault()

    var body: some Scene {
        WindowGroup {
            LocalizedAppShell(container: container)
        }
    }
}

private struct LocalizedAppShell: View {
    @ObservedObject var language: LanguageSettings
    let container: AppDependencyContainer

    init(container: AppDependencyContainer) {
        self.container = container
        _language = ObservedObject(wrappedValue: container.language)
    }

    var body: some View {
        RootView()
            .environmentObject(container)
            .environmentObject(language)
            .environmentObject(container.session)
            .environmentObject(container.favorites)
            .environmentObject(container.savedTrips)
            .environmentObject(container.cart)
            .environmentObject(container.userLocation)
            .environment(\.locale, AppLanguage.locale(for: language.languageTag))
            .id(language.languageTag)
    }
}
