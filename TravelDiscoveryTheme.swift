//
//  TravelDiscoveryTheme.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import SwiftUI

enum TravelDiscoveryTheme {
    static let accent = Color(red: 0.12, green: 0.55, blue: 0.62)
    static let accentWarm = Color(red: 0.95, green: 0.45, blue: 0.28)
    static let cardShadow = Color.black.opacity(0.08)

    static func groupedBackground(for scheme: ColorScheme) -> Color {
        Color(.systemGroupedBackground)
    }
}
