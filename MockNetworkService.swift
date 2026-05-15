//
//  MockNetworkService.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import Combine
import Foundation

final class MockNetworkService: NetworkServiceProtocol {
    private let queue = DispatchQueue(label: "wandermap.mock.network")

    private var almatyPlaces: [Place] {
        Self.makeAlmatyPlaces()
    }

    private static func stableUUID(_ index: Int) -> UUID {
        UUID(uuidString: "00000000-0000-0000-0000-\(String(format: "%012x", index))")!
    }

    private static func makeAlmatyPlaces() -> [Place] {
        let city = AppLanguage.localized("city.almaty")
        let rows: [(Int, String, String, Double, Double, PlaceCategory, String, Int, Int?)] = [
            (1, "place.kok_tobe.name", "place.kok_tobe.detail", 43.2331, 76.9576, .mountain, "kok_tobe", 4_500, nil),
            (2, "place.president_park.name", "place.president_park.detail", 43.1883, 76.8867, .park, "president_park", 0, 0),
            (3, "place.medeu.name", "place.medeu.detail", 43.1608, 77.0604, .mountain, "medeu", 2_000, 1_500),
            (4, "place.shymbulak.name", "place.shymbulak.detail", 43.1282, 77.0804, .mountain, "shymbulak", 6_500, 5_000),
            (5, "place.arbat.name", "place.arbat.detail", 43.2577, 76.9445, .cafe, "arbat", 0, 0),
            (6, "place.botanical.name", "place.botanical.detail", 43.2210, 76.9580, .park, "bot_sad", 1_000, 500),
            (7, "place.central_museum.name", "place.central_museum.detail", 43.2380, 76.9455, .museum, "central_museum", 1_000, 300),
            (8, "place.arts_museum.name", "place.arts_museum.detail", 43.2410, 76.9550, .museum, "museum_art", 500, 300),
            (9, "place.kasteev.name", "place.kasteev.detail", 43.2360, 76.9120, .museum, "kasteev_museum", 500, 800),
            (10, "place.bao.name", "place.bao.detail", 43.0500, 77.0700, .mountain, "bao", 0, 0),
            (11, "place.independence.name", "place.independence.detail", 43.2382, 76.9458, .monument, "monument", 0, 0),
            (12, "place.abay_opera.name", "place.abay_opera.detail", 43.2400, 76.9570, .theater, "opera_ballet", 6_000, 3_000),
            (13, "place.circus.name", "place.circus.detail", 43.2520, 76.9280, .theater, "circus", 4_000, 2_500),
            (14, "place.republic_palace.name", "place.republic_palace.detail", 43.2420, 76.9580, .theater, "republic_palace", 8_000, 5_000),
            (15, "place.philharmonic.name", "place.philharmonic.detail", 43.2560, 76.9440, .theater, "zhambyl", 3_500, 2_500),
            (16, "place.afisha_cafe.name", "place.afisha_cafe.detail", 43.2550, 76.9420, .cafe, "cafe", 2_500, nil),
            (17, "place.everjazz.name", "place.everjazz.detail", 43.2570, 76.9435, .cafe, "jazz", 5_000, 4_000)
        ]
        return rows.map { row in
            Place(
                id: stableUUID(row.0),
                name: AppLanguage.localized(row.1),
                detail: AppLanguage.localized(row.2),
                latitude: row.3,
                longitude: row.4,
                category: row.5,
                city: city,
                pricing: PlacePricing(adultKZT: row.7, studentKZT: row.8),
                heroAssetName: row.6
            )
        }
    }

    func login(email: String, password: String) -> AnyPublisher<UserProfile, NetworkError> {
        deferred {
            guard !email.trimmingCharacters(in: .whitespaces).isEmpty, password.count >= 4 else {
                throw NetworkError.unauthorized
            }
            return UserProfile(
                id: UUID(),
                displayName: email.split(separator: "@").first.map(String.init) ?? "Traveler",
                email: email,
                countriesVisited: 1,
                savedPlaceCount: 8,
                placesVisitedInAlmaty: 12
            )
        }
    }

    func fetchFeed() -> AnyPublisher<[FeedItem], NetworkError> {
        let places = almatyPlaces
        return deferred {
            [
                FeedItem(
                    id: UUID(),
                    title: AppLanguage.localized("feed.may.kok_tobe.title"),
                    creator: "@almaty_views",
                    caption: AppLanguage.localized("feed.may.kok_tobe.caption"),
                    priceLine: AppLanguage.localized("feed.may.kok_tobe.price"),
                    detailDescription: AppLanguage.localized("feed.may.kok_tobe.detail"),
                    systemImageName: "mountain.2.fill",
                    relatedPlaceIDs: [places[0].id],
                    detectedCategories: [.mountain],
                    ratingLine: "4.9 (980)",
                    durationLine: AppLanguage.localized("feed.duration.half_day"),
                    heroAssetName: "kok_tobe"
                ),
                FeedItem(
                    id: UUID(),
                    title: AppLanguage.localized("feed.may.medeu.title"),
                    creator: "@mountain_day",
                    caption: AppLanguage.localized("feed.may.medeu.caption"),
                    priceLine: AppLanguage.localized("feed.may.medeu.price"),
                    detailDescription: AppLanguage.localized("feed.may.medeu.detail"),
                    systemImageName: "snowflake",
                    relatedPlaceIDs: [places[2].id],
                    detectedCategories: [.mountain],
                    ratingLine: "4.8 (640)",
                    durationLine: AppLanguage.localized("feed.duration.half_day"),
                    heroAssetName: "medeu"
                ),
                FeedItem(
                    id: UUID(),
                    title: AppLanguage.localized("feed.may.shymbulak.title"),
                    creator: "@ski_almaty",
                    caption: AppLanguage.localized("feed.may.shymbulak.caption"),
                    priceLine: AppLanguage.localized("feed.may.shymbulak.price"),
                    detailDescription: AppLanguage.localized("feed.may.shymbulak.detail"),
                    systemImageName: "figure.skiing.downhill",
                    relatedPlaceIDs: [places[3].id],
                    detectedCategories: [.mountain],
                    ratingLine: "4.9 (1.1k)",
                    durationLine: AppLanguage.localized("feed.duration.full_day"),
                    heroAssetName: "shymbulak"
                ),
                FeedItem(
                    id: UUID(),
                    title: AppLanguage.localized("feed.may.arts.title"),
                    creator: "@modern_almaty",
                    caption: AppLanguage.localized("feed.may.arts.caption"),
                    priceLine: AppLanguage.localized("feed.may.arts.price"),
                    detailDescription: AppLanguage.localized("feed.may.arts.detail"),
                    systemImageName: "paintpalette.fill",
                    relatedPlaceIDs: [places[7].id],
                    detectedCategories: [.museum],
                    ratingLine: "4.7 (180)",
                    durationLine: AppLanguage.localized("feed.duration.two_hours"),
                    heroAssetName: "museum_art"
                ),
                FeedItem(
                    id: UUID(),
                    title: AppLanguage.localized("feed.may.circus.title"),
                    creator: "@family_almaty",
                    caption: AppLanguage.localized("feed.may.circus.caption"),
                    priceLine: AppLanguage.localized("feed.may.circus.price"),
                    detailDescription: AppLanguage.localized("feed.may.circus.detail"),
                    systemImageName: "figure.jumprope",
                    relatedPlaceIDs: [places[12].id],
                    detectedCategories: [.theater],
                    ratingLine: "4.6 (420)",
                    durationLine: AppLanguage.localized("feed.duration.evening"),
                    heroAssetName: "circus"
                ),
                FeedItem(
                    id: UUID(),
                    title: AppLanguage.localized("feed.may.botanical.title"),
                    creator: "@almaty_spring",
                    caption: AppLanguage.localized("feed.may.botanical.caption"),
                    priceLine: AppLanguage.localized("feed.may.botanical.price"),
                    detailDescription: AppLanguage.localized("feed.may.botanical.detail"),
                    systemImageName: "leaf.fill",
                    relatedPlaceIDs: [places[5].id],
                    detectedCategories: [.park],
                    ratingLine: "4.9 (412)",
                    durationLine: AppLanguage.localized("feed.duration.half_day"),
                    heroAssetName: "bot_sad"
                ),
                FeedItem(
                    id: UUID(),
                    title: AppLanguage.localized("feed.may.family_park.title"),
                    creator: "@family_almaty",
                    caption: AppLanguage.localized("feed.may.family_park.caption"),
                    priceLine: AppLanguage.localized("feed.may.family_park.price"),
                    detailDescription: AppLanguage.localized("feed.may.family_park.detail"),
                    systemImageName: "figure.2.and.child.holdinghands",
                    relatedPlaceIDs: [places[1].id],
                    detectedCategories: [.park],
                    ratingLine: "4.5 (320)",
                    durationLine: AppLanguage.localized("feed.duration.half_day"),
                    heroAssetName: "president_park"
                ),
                FeedItem(
                    id: UUID(),
                    title: AppLanguage.localized("feed.may.opera.title"),
                    creator: "@culture_almaty",
                    caption: AppLanguage.localized("feed.may.opera.caption"),
                    priceLine: AppLanguage.localized("feed.may.opera.price"),
                    detailDescription: AppLanguage.localized("feed.may.opera.detail"),
                    systemImageName: "theatermasks.fill",
                    relatedPlaceIDs: [places[11].id],
                    detectedCategories: [.theater],
                    ratingLine: "4.8 (760)",
                    durationLine: AppLanguage.localized("feed.duration.evening"),
                    heroAssetName: "opera_ballet"
                )
            ]
        }
    }

    func fetchNearbyPlaces() -> AnyPublisher<[Place], NetworkError> {
        deferred { [weak self] in self?.almatyPlaces ?? [] }
    }

    func fetchAfisha() -> AnyPublisher<[EventPoster], NetworkError> {
        Deferred {
            Future { [weak self] promise in
                self?.queue.async {
                    Task { @MainActor in
                        let remote = await AfishaRemoteLoader.loadPostersForDisplay()
                        let fallback = Self.makeStaticCinemaPosters()
                        var seen = Set<String>()
                        var cinema: [EventPoster] = []
                        for poster in remote + fallback {
                            let key = poster.title.lowercased()
                            guard seen.insert(key).inserted else { continue }
                            cinema.append(poster)
                        }
                        let local = Self.makeStaticAfishaPosters()
                        promise(.success(cinema + local))
                    }
                }
            }
        }
        .eraseToAnyPublisher()
    }

    private static func makeStaticCinemaPosters() -> [EventPoster] {
        [
            cinemaPoster(201, "afisha.movie.beast.title", "Beast"),
            cinemaPoster(202, "afisha.movie.mangyshlaq.title", "Mangyshlaq-Express"),
            cinemaPoster(203, "afisha.movie.sheep.title", "The_Sheep_Detectives"),
            cinemaPoster(204, "afisha.movie.bodycam.title", "Bodycam")
        ]
    }

    private static func cinemaPoster(_ index: Int, _ titleKey: String, _ slug: String) -> EventPoster {
        let posterURL = URL(string: "https://cdn.kino.kz/movies/\(slug)/p168x242.webp")
        let trailerURL = URL(string: "https://cdn.kino.kz/movies/\(slug)/MovieVideo1.mp4")
        return EventPoster(
            id: stableUUID(index),
            title: AppLanguage.localized(titleKey),
            summary: AppLanguage.localized("afisha.kino.summary"),
            dateLine: AppLanguage.localized("afisha.kino.date_line"),
            venueLine: AppLanguage.localized("afisha.kino.venue_line"),
            tag: AppLanguage.localized("afisha.tag.kino"),
            systemImageName: "film.fill",
            ticketPriceLine: AppLanguage.localized("afisha.price.from_2500"),
            kind: .cinema,
            imageURL: posterURL,
            trailerURL: trailerURL
        )
    }

    private static func makeStaticAfishaPosters() -> [EventPoster] {
        [
            staticPoster(
                101, "afisha.kairat.title", "afisha.kairat.summary", "afisha.kairat.date", "afisha.kairat.venue",
                "afisha.tag.concert", "kairat_nurtas", "music.mic", "afisha.price.from_6000", .concert
            ),
            staticPoster(
                102, "afisha.abay_opera.title", "afisha.abay_opera.summary", "afisha.abay_opera.date", "afisha.abay_opera.venue",
                "afisha.tag.opera", "opera_ballet", "theatermasks.fill", "afisha.price.from_6000", .opera
            ),
            staticPoster(
                103, "afisha.einstein.title", "afisha.einstein.summary", "afisha.einstein.date", "afisha.einstein.venue",
                "afisha.tag.theater", "zhambyl", "theatermasks.fill", "afisha.price.from_4000", .theater
            ),
            staticPoster(
                104, "afisha.republic_palace.title", "afisha.republic_palace.summary", "afisha.republic_palace.date", "afisha.republic_palace.venue",
                "afisha.tag.concert", "republic_palace", "pianokeys", "afisha.price.from_3500", .concert
            ),
            staticPoster(
                105, "afisha.philharmonic.title", "afisha.philharmonic.summary", "afisha.philharmonic.date", "afisha.philharmonic.venue",
                "afisha.tag.classical", "zhambyl", "music.note.list", "afisha.price.from_2500", .concert
            ),
            staticPoster(
                106, "afisha.everjazz.title", "afisha.everjazz.summary", "afisha.everjazz.date", "afisha.everjazz.venue",
                "afisha.tag.jazz", "jazz", "saxophone.fill", "afisha.price.from_3000", .concert
            ),
            staticPoster(
                107, "afisha.solana.title", "afisha.solana.summary", "afisha.solana.date", "afisha.solana.venue",
                "afisha.tag.festival", "republic_palace", "star.fill", "afisha.price.from_8000", .show
            ),
            staticPoster(
                108, "afisha.circus.title", "afisha.circus.summary", "afisha.circus.date", "afisha.circus.venue",
                "afisha.tag.show", "circus", "figure.jumprope", "afisha.price.from_2500", .show
            ),
            staticPoster(
                109, "afisha.studfest.title", "afisha.studfest.summary", "afisha.studfest.date", "afisha.studfest.venue",
                "afisha.tag.student", "republic_palace", "graduationcap.fill", "afisha.price.from_1500", .concert
            ),
            staticPoster(
                110, "afisha.museum_night.title", "afisha.museum_night.summary", "afisha.museum_night.date", "afisha.museum_night.venue",
                "afisha.tag.exhibition", "central_museum", "building.columns", "afisha.price.from_2000", .show
            )
        ]
    }

    private static func staticPoster(
        _ index: Int,
        _ titleKey: String,
        _ summaryKey: String,
        _ dateKey: String,
        _ venueKey: String,
        _ tagKey: String,
        _ asset: String,
        _ symbol: String,
        _ priceKey: String,
        _ kind: AfishaEventKind
    ) -> EventPoster {
        EventPoster(
            id: stableUUID(index),
            title: AppLanguage.localized(titleKey),
            summary: AppLanguage.localized(summaryKey),
            dateLine: AppLanguage.localized(dateKey),
            venueLine: AppLanguage.localized(venueKey),
            tag: AppLanguage.localized(tagKey),
            systemImageName: symbol,
            ticketPriceLine: AppLanguage.localized(priceKey),
            kind: kind,
            heroAssetName: asset
        )
    }

    func generateItinerary(prompt: String) -> AnyPublisher<ItineraryPlan, NetworkError> {
        let places = almatyPlaces
        return deferred {
            ItineraryPlannerEngine.build(prompt: prompt, places: places)
        }
    }

    static func mapPlaces() -> [Place] {
        makeAlmatyPlaces()
    }

    static func planningPlaces() -> [Place] {
        mapPlaces()
    }

    private func deferred<T>(_ work: @escaping @MainActor () throws -> T) -> AnyPublisher<T, NetworkError> {
        Deferred {
            Future { promise in
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                    do {
                        promise(.success(try work()))
                    } catch let error as NetworkError {
                        promise(.failure(error))
                    } catch {
                        promise(.failure(.unauthorized))
                    }
                }
            }
        }
        .eraseToAnyPublisher()
    }
}
