//
//  AppLayout.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import SwiftUI

enum AppLayout {
    static let edge: CGFloat = 20
    static let section: CGFloat = 22
    static let gridGap: CGFloat = 14
    static let cardGap: CGFloat = 16
    static let cardRadius: CGFloat = 18
    static let chipGap: CGFloat = 10

    static let discoverImageAspect: CGFloat = 1.12
    static let posterThumbWidth: CGFloat = 96
    static let posterThumbAspect: CGFloat = 2.0 / 3.0

    static let mapHeightRatio: CGFloat = 0.32
    static let tabBarReserve: CGFloat = 100
    static let detailHeroAspect: CGFloat = 16.0 / 10.0
}

extension View {
    func wanderGroupedBackground(_ scheme: ColorScheme) -> some View {
        background(TravelDiscoveryTheme.groupedBackground(for: scheme).ignoresSafeArea())
    }

    func wanderTabScrollInsets() -> some View {
        padding(.top, 12)
            .padding(.bottom, AppLayout.tabBarReserve)
    }

    func wanderScreenPadding() -> some View {
        padding(.horizontal, AppLayout.edge)
    }
}

struct WanderScreenHeader: View {
    let titleKey: String

    var body: some View {
        Text(AppLanguage.localized(titleKey))
            .font(.largeTitle.bold())
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 4)
    }
}

struct WanderFilterChipRow<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppLayout.chipGap) {
                content()
            }
            .padding(.vertical, 4)
        }
    }
}
