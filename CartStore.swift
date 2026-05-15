//
//  CartStore.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import Combine
import Foundation

struct CartLine: Identifiable, Hashable {
    let id = UUID()
    var title: String
    var price: String
}

@MainActor
final class CartStore: ObservableObject {
    @Published private(set) var lines: [CartLine] = []

    func addLine(title: String, price: String) {
        lines.append(CartLine(title: title, price: price))
    }

    func removeLine(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) {
            guard lines.indices.contains(index) else { continue }
            lines.remove(at: index)
        }
    }

    func removeLine(id: UUID) {
        lines.removeAll { $0.id == id }
    }

    func clear() {
        lines.removeAll()
    }
}
