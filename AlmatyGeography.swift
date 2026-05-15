//
//  AlmatyGeography.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import CoreLocation
import Foundation

enum AlmatyGeography {
    static let center = CLLocationCoordinate2D(latitude: 43.238949, longitude: 76.945465)
    static let defaultSpanDelta: CLLocationDegrees = 0.12

    private static let maxUserDistanceFromCenterMeters: CLLocationDistance = 75_000

    static func isWithinCityArea(_ coordinate: CLLocationCoordinate2D) -> Bool {
        let city = CLLocation(latitude: center.latitude, longitude: center.longitude)
        let point = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        return city.distance(from: point) <= maxUserDistanceFromCenterMeters
    }

    static func mapCenter(userCoordinate: CLLocationCoordinate2D?) -> CLLocationCoordinate2D {
        guard let userCoordinate, isWithinCityArea(userCoordinate) else { return center }
        return userCoordinate
    }
}
