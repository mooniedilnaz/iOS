//
//  MainTabView.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var container: AppDependencyContainer

    var body: some View {
        TabView {
            DiscoverScreen(container: container)
                .tabItem { Label("tab.discover", systemImage: "square.grid.2x2") }

            ExploreScreen(container: container)
                .tabItem { Label("tab.map", systemImage: "map") }

            AfishaScreen(container: container)
                .tabItem { Label("tab.afisha", systemImage: "ticket") }

            PlannerScreen(container: container)
                .tabItem { Label("tab.planner", systemImage: "sparkles") }

            ProfileScreen(container: container)
                .tabItem { Label("tab.profile", systemImage: "person.crop.circle") }
        }
        .tabViewStyle(.automatic)
        .tint(TravelDiscoveryTheme.accent)
        .accessibilityIdentifier(AccessibilityId.mainTab)
    }
}
