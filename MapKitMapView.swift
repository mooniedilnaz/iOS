//
//  MapKitMapView.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import MapKit
import SwiftUI

struct MapKitMapView: UIViewRepresentable {
    let places: [Place]
    var mapCenter: CLLocationCoordinate2D
    var onSelect: (Place) -> Void

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        map.delegate = context.coordinator
        map.showsUserLocation = true
        map.register(MKMarkerAnnotationView.self, forAnnotationViewWithReuseIdentifier: "pin")
        return map
    }

    func updateUIView(_ mapView: MKMapView, context: Context) {
        mapView.removeAnnotations(mapView.annotations.filter { !($0 is MKUserLocation) })
        let annotations = places.map { place -> MKPointAnnotation in
            let pin = MKPointAnnotation()
            pin.coordinate = CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude)
            pin.title = place.name
            pin.subtitle = place.detail
            return pin
        }
        mapView.addAnnotations(annotations)

        let region = MKCoordinateRegion(
            center: mapCenter,
            span: MKCoordinateSpan(
                latitudeDelta: AlmatyGeography.defaultSpanDelta,
                longitudeDelta: AlmatyGeography.defaultSpanDelta
            )
        )
        mapView.setRegion(region, animated: context.coordinator.didSetInitialRegion)
        context.coordinator.didSetInitialRegion = true
        context.coordinator.onSelect = onSelect
        context.coordinator.places = places
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(onSelect: onSelect, places: places)
    }

    final class Coordinator: NSObject, MKMapViewDelegate {
        var onSelect: (Place) -> Void
        var places: [Place]
        var didSetInitialRegion = false

        init(onSelect: @escaping (Place) -> Void, places: [Place]) {
            self.onSelect = onSelect
            self.places = places
        }

        func mapView(_ mapView: MKMapView, didSelect view: MKAnnotationView) {
            guard let title = view.annotation?.title ?? nil else { return }
            if let place = places.first(where: { $0.name == title }) {
                onSelect(place)
            }
        }
    }
}
