//
//  NearbyPlacesTableView.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import SwiftUI
import UIKit

struct NearbyPlacesTableView: UIViewControllerRepresentable {
    let places: [Place]
    var distances: [UUID: String]
    var onSelect: (Place) -> Void

    func makeUIViewController(context: Context) -> NearbyPlacesTableViewController {
        let controller = NearbyPlacesTableViewController()
        controller.onSelect = onSelect
        return controller
    }

    func updateUIViewController(_ controller: NearbyPlacesTableViewController, context: Context) {
        controller.onSelect = onSelect
        controller.update(places: places, distances: distances)
    }
}

final class NearbyPlacesTableViewController: UITableViewController {
    var onSelect: ((Place) -> Void)?
    private var places: [Place] = []
    private var distances: [UUID: String] = [:]

    init() {
        super.init(style: .insetGrouped)
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.accessibilityIdentifier = AccessibilityId.nearbyTable
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    func update(places: [Place], distances: [UUID: String]) {
        self.places = places
        self.distances = distances
        tableView.reloadData()
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        places.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let place = places[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        var content = cell.defaultContentConfiguration()
        content.text = place.name
        content.secondaryText = [place.category.rawValue.capitalized, place.demoPriceLine, distances[place.id]]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
            .joined(separator: " · ")
        cell.contentConfiguration = content
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        onSelect?(places[indexPath.row])
    }

    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        AppLanguage.localized("map.nearby.header")
    }
}
