//
//  AppLanguage.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import Foundation
import SwiftUI

public enum AppLanguage {
    public static let storageKey = "wandermap.languageTag"

    public static func locale(for tag: String) -> Locale {
        switch tag {
        case "kk": Locale(identifier: "kk")
        default: Locale(identifier: "en")
        }
    }

    public static var activeTag: String {
        UserDefaults.standard.string(forKey: storageKey) ?? "en"
    }

    private static func bundle(for tag: String) -> Bundle {
        guard let path = Bundle.main.path(forResource: tag, ofType: "lproj"),
              let bundle = Bundle(path: path) else {
            return .main
        }
        return bundle
    }

    public static func localized(_ key: String) -> String {
        let tag = activeTag
        let translated = bundle(for: tag).localizedString(forKey: key, value: nil, table: nil)
        if translated != key { return translated }
        return Bundle.main.localizedString(forKey: key, value: key, table: nil)
    }
}
