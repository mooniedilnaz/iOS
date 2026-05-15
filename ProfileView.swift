//
//  ProfileView.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//
import SwiftUI

struct ProfileScreen: View {
    @EnvironmentObject private var favorites: FavoritesStore
    @EnvironmentObject private var savedTrips: SavedTripsStore
    @EnvironmentObject private var cart: CartStore
    @EnvironmentObject private var container: AppDependencyContainer
    @StateObject private var viewModel: ProfileViewModel

    init(container: AppDependencyContainer) {
        _viewModel = StateObject(wrappedValue: ProfileViewModel(session: container.session))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppLayout.section) {
                    if let profile = viewModel.profile {
                        HStack(spacing: 16) {
                            Image(systemName: "person.crop.circle.fill")
                                .font(.system(size: 60))
                                .foregroundStyle(TravelDiscoveryTheme.accent)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(profile.displayName).font(.title2.bold())
                                Text(profile.email).font(.subheadline).foregroundStyle(.secondary)
                            }
                        }

                        ProfileStatsHostingBridge(
                            countriesVisited: profile.countriesVisited,
                            savedPlaces: favorites.favoriteIDs.count,
                            almatyPlaces: profile.placesVisitedInAlmaty
                        )
                        .frame(height: 80)

                        VStack(spacing: 4) {
                            NavigationLink {
                                SavedPlacesScreen(container: container)
                            } label: {
                                Label(AppLanguage.localized("profile.saved_places"), systemImage: "heart.fill")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.vertical, 12)
                            }

                            NavigationLink {
                                SavedTripsScreen()
                            } label: {
                                Label(AppLanguage.localized("profile.saved_trips"), systemImage: "suitcase.fill")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.vertical, 12)
                            }

                            NavigationLink {
                                CartScreen()
                            } label: {
                                Label(AppLanguage.localized("tab.cart"), systemImage: "cart")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.vertical, 12)
                            }

                            NavigationLink {
                                SettingsScreen()
                            } label: {
                                Label(AppLanguage.localized("tab.settings"), systemImage: "gearshape")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.vertical, 12)
                            }

                            NavigationLink {
                                AssistChatScreen()
                            } label: {
                                Label(AppLanguage.localized("assist.title"), systemImage: "bubble.left.and.bubble.right")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.vertical, 12)
                            }
                        }

                        Button(role: .destructive, action: viewModel.signOut) {
                            Text(AppLanguage.localized("profile.sign_out"))
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .padding(.top, 8)
                        .accessibilityIdentifier(AccessibilityId.profileSignOut)
                    } else {
                        Text(AppLanguage.localized("profile.missing")).foregroundStyle(.secondary)
                    }
                }
                .wanderScreenPadding()
                .wanderTabScrollInsets()
            }
            .navigationTitle("tab.profile")
            .navigationBarTitleDisplayMode(.inline)
            .accessibilityIdentifier(AccessibilityId.profileRoot)
        }
    }
}
