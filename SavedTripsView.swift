//
//  SavedTripsView.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import SwiftUI

struct SavedTripsScreen: View {
    @EnvironmentObject private var savedTrips: SavedTripsStore

    var body: some View {
        List(savedTrips.trips) { trip in
            VStack(alignment: .leading, spacing: 4) {
                Text(trip.name).font(.headline)
                Text(trip.destination).font(.caption).foregroundStyle(.secondary)
                Text(trip.startDate.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption2).foregroundStyle(.tertiary)
            }
        }
        .navigationTitle(AppLanguage.localized("profile.saved_trips"))
    }
}
