//
//  DistanceFormatting.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import CoreLocation
import Foundation

enum DistanceFormatting {
    static func metersNearAlmaty(from userCoordinate: CLLocationCoordinate2D?, to place: Place) -> Double {
        let origin = AlmatyGeography.mapCenter(userCoordinate: userCoordinate)
        let a = CLLocation(latitude: origin.latitude, longitude: origin.longitude)
        let b = CLLocation(latitude: place.latitude, longitude: place.longitude)
        return a.distance(from: b)
    }

    static func formattedMeters(_ meters: Double) -> String {
        if meters < 1000 {
            return String(format: "%.0f m", meters)
        }
        return String(format: "%.1f km", meters / 1000)
    }

    static func formattedNearAlmaty(from userCoordinate: CLLocationCoordinate2D?, to place: Place) -> String {
        formattedMeters(metersNearAlmaty(from: userCoordinate, to: place))
    }
}
