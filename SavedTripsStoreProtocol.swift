//
//  SavedTripsStoreProtocol.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//


import Foundation

protocol SavedTripsStoreProtocol: AnyObject {
    var trips: [Trip] { get }
    func addTrip(_ trip: Trip)
}
