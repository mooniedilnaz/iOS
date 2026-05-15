//
//  CartScreen.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import SwiftUI

struct CartScreen: View {
    @EnvironmentObject private var cart: CartStore

    var body: some View {
        List {
            if cart.lines.isEmpty {
                Text(AppLanguage.localized("cart.empty")).foregroundStyle(.secondary)
            } else {
                ForEach(cart.lines) { line in
                    HStack {
                        Text(line.title)
                        Spacer()
                        Text(line.price).foregroundStyle(.secondary)
                    }
                }
                .onDelete { cart.removeLine(at: $0) }
            }
        }
        .navigationTitle(AppLanguage.localized("tab.cart"))
        .toolbar {
            if !cart.lines.isEmpty {
                Button(AppLanguage.localized("cart.clear")) { cart.clear() }
            }
        }
    }
}
