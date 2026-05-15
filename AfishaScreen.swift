//
//  AfishaScreen.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import SwiftUI
import UIKit

struct AfishaScreen: View {
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var cart: CartStore
    @StateObject private var viewModel: AfishaViewModel
    @State private var showAddedAlert = false

    init(container: AppDependencyContainer) {
        _viewModel = StateObject(wrappedValue: AfishaViewModel(network: container.network, language: container.language))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                TravelDiscoveryTheme.groupedBackground(for: colorScheme).ignoresSafeArea()
                if viewModel.isLoading && viewModel.posters.isEmpty {
                    ProgressView(AppLanguage.localized("afisha.loading"))
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            WanderScreenHeader(titleKey: "tab.afisha")
                            afishaFilterBar

                            if viewModel.posters.isEmpty {
                                Text(AppLanguage.localized("afisha.filter.empty"))
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                                    .frame(maxWidth: .infinity)
                                    .padding(.top, 24)
                            } else {
                                LazyVStack(spacing: 14) {
                                    ForEach(viewModel.posters) { poster in
                                        NavigationLink(value: poster) {
                                            AfishaCardView(poster: poster) {
                                                cart.addLine(
                                                    title: poster.title,
                                                    price: poster.ticketPriceLine ?? AppLanguage.localized("afisha.price.demo")
                                                )
                                                showAddedAlert = true
                                            }
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                        .padding(.bottom, 100)
                    }
                    .scrollIndicators(.hidden)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: EventPoster.self) { poster in
                AfishaEventDetailView(poster: poster)
            }
            .accessibilityIdentifier(AccessibilityId.afishaRoot)
            .onAppear { viewModel.load() }
            .refreshable { viewModel.load() }
            .alert(AppLanguage.localized("cart.added_title"), isPresented: $showAddedAlert) {
                Button(AppLanguage.localized("common.done"), role: .cancel) {}
            } message: {
                Text(AppLanguage.localized("cart.added_message"))
            }
        }
    }

    private var afishaFilterBar: some View {
        WanderFilterChipRow {
            ForEach(AfishaFilter.allCases) { filter in
                Button {
                    viewModel.categoryFilter = filter
                } label: {
                    Text(AppLanguage.localized(filter.titleKey))
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(
                            viewModel.categoryFilter == filter
                                ? TravelDiscoveryTheme.accent
                                : Color(.secondarySystemBackground),
                            in: Capsule()
                        )
                        .foregroundStyle(viewModel.categoryFilter == filter ? .white : .primary)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct AfishaCardView: View {
    let poster: EventPoster
    var onBuy: () -> Void

    private let thumbWidth: CGFloat = 88
    private let thumbHeight: CGFloat = 128

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 14) {
                AfishaThumbView(poster: poster, width: thumbWidth, height: thumbHeight)

                VStack(alignment: .leading, spacing: 6) {
                    if let tag = poster.tag {
                        Text(tag)
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(.teal.opacity(0.15), in: Capsule())
                    }
                    Text(poster.title)
                        .font(.headline)
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)
                    Text(poster.dateLine)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(poster.venueLine)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            Text(poster.summary)
                .font(.subheadline)
                .lineLimit(2)
                .foregroundStyle(.secondary)

            HStack(alignment: .center) {
                if let price = poster.ticketPriceLine {
                    Text(price)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 8)
                Button(AppLanguage.localized("afisha.buy_ticket"), action: onBuy)
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(Color.black, in: Capsule())
                    .foregroundStyle(.white)
                    .buttonStyle(.plain)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(.secondarySystemBackground)))
    }
}

private struct AfishaThumbView: View {
    let poster: EventPoster
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Group {
                if let url = poster.imageURL {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case let .success(image):
                            image.resizable().scaledToFill()
                        default:
                            placeholder
                        }
                    }
                } else if let asset = poster.heroAssetName, UIImage(named: asset) != nil {
                    Image(asset).resizable().scaledToFill()
                } else {
                    placeholder
                }
            }
            .frame(width: width, height: height)
            .clipped()

            if poster.trailerURL != nil {
                Image(systemName: "play.circle.fill")
                    .font(.title3)
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.white, .black.opacity(0.5))
                    .padding(6)
            }
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var placeholder: some View {
        ZStack {
            LinearGradient(
                colors: [TravelDiscoveryTheme.accent.opacity(0.85), TravelDiscoveryTheme.accentWarm.opacity(0.75)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Image(systemName: poster.systemImageName)
                .font(.system(size: 28))
                .foregroundStyle(.white.opacity(0.35))
        }
    }
}
