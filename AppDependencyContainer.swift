//
//  AppDependencyContainer.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import Combine
import Foundation

@MainActor
final class AppDependencyContainer: ObservableObject {
    let network: NetworkServiceProtocol
    let session: UserSessionStore
    let favorites: FavoritesStore
    let savedTrips: SavedTripsStore
    let userLocation: UserLocationService
    let cart: CartStore
    let language: LanguageSettings

    private var cancellables = Set<AnyCancellable>()

    init(
        network: NetworkServiceProtocol,
        session: UserSessionStore,
        favorites: FavoritesStore,
        savedTrips: SavedTripsStore,
        userLocation: UserLocationService,
        cart: CartStore,
        language: LanguageSettings
    ) {
        self.network = network
        self.session = session
        self.favorites = favorites
        self.savedTrips = savedTrips
        self.userLocation = userLocation
        self.cart = cart
        self.language = language

        language.objectWillChange
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
    }

    static func makeDefault() -> AppDependencyContainer {
        let language = LanguageSettings()
        let session = UserSessionStore()
        session.signIn(
            UserProfile(
                id: UUID(),
                displayName: AppLanguage.localized("demo.user.name"),
                email: "explorer@almaty.kz",
                countriesVisited: 1,
                savedPlaceCount: 0,
                placesVisitedInAlmaty: 12
            )
        )
        return AppDependencyContainer(
            network: MockNetworkService(),
            session: session,
            favorites: FavoritesStore(),
            savedTrips: SavedTripsStore(seedTrips: [
                Trip(
                    id: UUID(),
                    name: AppLanguage.localized("saved.trip.weekend"),
                    destination: AppLanguage.localized("city.almaty"),
                    startDate: Date(),
                    placeIDs: []
                )
            ]),
            userLocation: UserLocationService(),
            cart: CartStore(),
            language: language
        )
    }
}
