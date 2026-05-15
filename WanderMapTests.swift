//
//  WanderMapTests.swift
//  WanderMapTests
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import Combine
import CoreLocation
import SwiftUI
import XCTest

import WanderMap
@testable import WanderMap

private final class MockUserSession: UserSessionProtocol {
    var currentProfile: UserProfile?
    func signIn(_ profile: UserProfile) { currentProfile = profile }
    func signOut() { currentProfile = nil }
}

final class WanderMapTests: XCTestCase {
    override func setUp() {
        super.setUp()
        UserDefaults.standard.set("en", forKey: AppLanguage.storageKey)
    }

    @MainActor
    func testMockNetworkServiceFetchFeedReturnsEightAlmatyPosts() async throws {
        let items = try await feedItems(from: MockNetworkService())
        XCTAssertEqual(items.count, 8)
    }

    @MainActor
    func testMockNetworkServiceFetchNearbyPlacesReturnsAlmatyOnly() async throws {
        let places = try await nearbyPlaces(from: MockNetworkService())
        XCTAssertFalse(places.isEmpty)
        let almaty = AppLanguage.localized("city.almaty")
        XCTAssertTrue(places.allSatisfy { $0.city == almaty })
    }

    func testALoginViewModelShowsValidationError() {
        let done = expectation(description: "login validation")
        Task { @MainActor in
            let session = MockUserSession()
            let viewModel = LoginViewModel(network: MockNetworkService(), session: session)
            viewModel.email = ""
            viewModel.password = "ab"
            viewModel.login()
            XCTAssertEqual(
                viewModel.errorMessage,
                AppLanguage.localized("login.error.validation")
            )
            XCTAssertNil(session.currentProfile)
            done.fulfill()
        }
        wait(for: [done], timeout: 3)
    }

    func testAssistBasicReplyMapKeyword() {
        let reply = AssistBasicReplyEngine.reply(for: "where is the map")
        XCTAssertTrue(reply.contains(AppLanguage.localized("assist.reply.nearby.intro")))
    }

    func testAssistItineraryReplyIncludesDayBlocks() {
        let reply = AssistBasicReplyEngine.reply(for: "2 day mountain route in Almaty")
        XCTAssertTrue(reply.contains(AppLanguage.localized("planner.day1")))
        XCTAssertTrue(reply.contains(AppLanguage.localized("planner.summary.mountain")))
    }

    func testAssistEatReplyListsMapCafesOnly() {
        let reply = AssistBasicReplyEngine.reply(for: "где поесть")
        XCTAssertTrue(reply.contains(AppLanguage.localized("assist.reply.eat.intro")))
        XCTAssertTrue(reply.contains(AppLanguage.localized("place.category.cafe")))
    }

    func testAssistLookupReturnsNamedMapPin() {
        let reply = AssistBasicReplyEngine.reply(for: "medeu")
        XCTAssertTrue(reply.contains(AppLanguage.localized("place.category.mountain")))
    }

    func testAssistFreeReplyListsFreePlaces() {
        let reply = AssistBasicReplyEngine.reply(for: "бесплатные места рядом")
        XCTAssertTrue(reply.contains(AppLanguage.localized("assist.reply.free.intro")))
        XCTAssertTrue(reply.contains(AppLanguage.localized("price.free_entry")))
    }

    func testDistanceUsesAlmatyCenterWhenSimulatorIsFarAway() {
        let sf = CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194)
        let place = Place(
            id: UUID(),
            name: "Kok Tobe",
            detail: "Test",
            latitude: 43.2331,
            longitude: 76.9576,
            category: .mountain,
            city: "Almaty",
            pricing: PlacePricing(adultKZT: 4_500, studentKZT: nil)
        )
        let meters = DistanceFormatting.metersNearAlmaty(from: sf, to: place)
        XCTAssertLessThan(meters, 20_000)
        XCTAssertGreaterThan(meters, 100)
        XCTAssertFalse(AlmatyGeography.isWithinCityArea(sf))
    }

    /// Snapshot-style render test (runs last — name starts with Z).
    @MainActor
    func testZDiscoverScreenSnapshotRendersNonEmptyImage() {
        let container = AppDependencyContainer.makeDefault()
        let root = DiscoverScreen(container: container)
            .environmentObject(container.favorites)

        let host = UIHostingController(rootView: root)
        host.view.frame = CGRect(x: 0, y: 0, width: 390, height: 700)
        host.view.layoutIfNeeded()

        let image = UIGraphicsImageRenderer(size: host.view.bounds.size).image { _ in
            host.view.drawHierarchy(in: host.view.bounds, afterScreenUpdates: true)
        }
        XCTAssertGreaterThan(image.size.width, 0)
        XCTAssertGreaterThan(image.size.height, 0)
        XCTAssertGreaterThan(image.pngData()?.count ?? 0, 1000)
    }

    @MainActor
    private func feedItems(from service: MockNetworkService) async throws -> [FeedItem] {
        try await withCheckedThrowingContinuation { continuation in
            var cancellable: AnyCancellable?
            cancellable = service.fetchFeed()
                .sink(
                    receiveCompletion: { completion in
                        if case .failure(let error) = completion {
                            continuation.resume(throwing: error)
                        }
                    },
                    receiveValue: { items in
                        continuation.resume(returning: items)
                        cancellable?.cancel()
                    }
                )
        }
    }

    @MainActor
    private func nearbyPlaces(from service: MockNetworkService) async throws -> [Place] {
        try await withCheckedThrowingContinuation { continuation in
            var cancellable: AnyCancellable?
            cancellable = service.fetchNearbyPlaces()
                .sink(
                    receiveCompletion: { completion in
                        if case .failure(let error) = completion {
                            continuation.resume(throwing: error)
                        }
                    },
                    receiveValue: { places in
                        continuation.resume(returning: places)
                        cancellable?.cancel()
                    }
                )
        }
    }
}
