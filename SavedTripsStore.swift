//
//  SavedTripsStore.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import Combine
import Foundation

@MainActor
final class SavedTripsStore: ObservableObject, SavedTripsStoreProtocol {
    @Published private(set) var trips: [Trip]

    init(seedTrips: [Trip] = []) {
        trips = seedTrips
    }

    func addTrip(_ trip: Trip) {
        trips.insert(trip, at: 0)
    }
}
