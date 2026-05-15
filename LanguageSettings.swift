//
//  LanguageSettings.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import Combine
import Foundation

@MainActor
final class LanguageSettings: ObservableObject {
    @Published var languageTag: String {
        didSet {
            guard oldValue != languageTag else { return }
            UserDefaults.standard.set(languageTag, forKey: AppLanguage.storageKey)
            UserDefaults.standard.set([languageTag], forKey: "AppleLanguages")
        }
    }

    init() {
        languageTag = UserDefaults.standard.string(forKey: AppLanguage.storageKey) ?? "en"
    }
}
