//
//  SettingsScreen.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import SwiftUI

struct SettingsScreen: View {
    @EnvironmentObject private var languageSettings: LanguageSettings
    @AppStorage("wandermap.offlineMaps") private var offlineMaps = false

    var body: some View {
        Form {
            Section(AppLanguage.localized("settings.language")) {
                Picker(AppLanguage.localized("settings.language_picker"), selection: $languageSettings.languageTag) {
                    Text(AppLanguage.localized("settings.language.en")).tag("en")
                    Text(AppLanguage.localized("settings.language.kk")).tag("kk")
                }
                .pickerStyle(.inline)
            }
            Section(AppLanguage.localized("settings.maps")) {
                Toggle(AppLanguage.localized("settings.offline_maps"), isOn: $offlineMaps)
            }
            Section(AppLanguage.localized("settings.about")) {
                LabeledContent(AppLanguage.localized("settings.version"), value: "1.0")
                Text(AppLanguage.localized("settings.about_text"))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("tab.settings")
    }
}
