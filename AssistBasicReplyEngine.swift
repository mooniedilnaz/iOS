//
//  AssistBasicReplyEngine.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import CoreLocation
import Foundation

enum AssistBasicReplyEngine {
    static func reply(for rawQuestion: String, userCoordinate: CLLocationCoordinate2D? = nil) -> String {
        let q = rawQuestion.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return AppLanguage.localized("assist.answer.empty") }

        let places = MockNetworkService.mapPlaces()

        if matches(q, ["hello", "hi", "сәлем", "привет", "салем", "салам"]) {
            return AppLanguage.localized("assist.answer.hello")
        }

        if let placeReply = AssistPlaceRecommender.reply(for: rawQuestion, places: places, userCoordinate: userCoordinate) {
            return placeReply
        }

        if ItineraryPlannerEngine.isItineraryQuestion(rawQuestion) {
            return ItineraryPlannerEngine.chatReply(for: rawQuestion, places: places)
        }

        if matches(q, ["afisha", "афиша", "solana", "солана", "концерт", "concert", "festival", "фест", "кино", "film", "фильм"]) {
            return AppLanguage.localized("assist.answer.afisha")
        }
        if matches(q, ["save", "favorite", "таңдау", "сақта", "heart", "жүрек"]) {
            return AppLanguage.localized("assist.answer.saved")
        }
        if matches(q, ["aesthetic", "photo", "фото", "әдемі", "instagram", "сурет"]) {
            return placeListOrStatic(
                places: places.filter { [.park, .museum, .monument].contains($0.category) }.prefix(4),
                userCoordinate: userCoordinate,
                introKey: "assist.reply.go.intro",
                fallback: AppLanguage.localized("assist.answer.aesthetic")
            )
        }
        if matches(q, ["music", "музыка", "jazz", "джаз", "оркестр", "қайрат", "nurtas"]) {
            return placeListOrStatic(
                places: places.filter { $0.category == .cafe || $0.category == .theater }.prefix(4),
                userCoordinate: userCoordinate,
                introKey: "assist.reply.music.intro",
                fallback: AppLanguage.localized("assist.answer.music")
            )
        }
        if matches(q, ["date", "boyfriend", "девушк", "романт", "кездесу", "кездес"]) {
            return AppLanguage.localized("assist.answer.date")
        }
        if matches(q, ["friend", "достар", "друзья", "company", "той"]) {
            return AppLanguage.localized("assist.answer.friends")
        }
        if matches(q, ["map", "карта"]) {
            return AssistPlaceRecommender.reply(for: "nearby places", places: places, userCoordinate: userCoordinate)
                ?? AppLanguage.localized("assist.answer.map")
        }
        if matches(q, ["family", "отбасы", "семья", "бала", "kids"]) {
            return placeListOrStatic(
                places: places.filter { [.park, .theater].contains($0.category) }.prefix(5),
                userCoordinate: userCoordinate,
                introKey: "assist.reply.family.intro",
                fallback: AppLanguage.localized("assist.answer.family")
            )
        }
        if matches(q, ["may", "мамыр", "май", "мая"]) {
            return AppLanguage.localized("assist.answer.may")
        }
        if matches(q, ["көк төбе", "kok tobe", "медеу", "medeu", "шымбұлақ", "shymbulak"]) {
            if let lookup = AssistPlaceRecommender.lookupReply(question: rawQuestion, places: places, userCoordinate: userCoordinate) {
                return lookup
            }
        }
        if matches(q, ["тау", "mountain"]) && ItineraryPlannerEngine.isItineraryQuestion(rawQuestion) {
            return ItineraryPlannerEngine.chatReply(for: rawQuestion, places: places)
        }
        if matches(q, ["тау", "mountain"]) {
            return AssistPlaceRecommender.reply(for: "mountain places on map", places: places, userCoordinate: userCoordinate)
                ?? AppLanguage.localized("assist.answer.fallback")
        }
        if matches(q, ["budget", "арзан", "cheap", "бюджет", "қымбат емес"]) {
            return AssistPlaceRecommender.reply(for: "free places nearby", places: places, userCoordinate: userCoordinate)
                ?? AppLanguage.localized("assist.answer.budget")
        }
        if matches(q, ["free", "тегін", "бесплат"]) {
            return AssistPlaceRecommender.reply(for: "free places", places: places, userCoordinate: userCoordinate)
                ?? AppLanguage.localized("assist.answer.free")
        }

        return AppLanguage.localized("assist.answer.fallback")
    }

    private static func placeListOrStatic(
        places: ArraySlice<Place>,
        userCoordinate: CLLocationCoordinate2D?,
        introKey: String,
        fallback: String
    ) -> String {
        guard !places.isEmpty else { return fallback }
        let list = places.map { place in
            let distance = DistanceFormatting.formattedNearAlmaty(from: userCoordinate, to: place)
            let price = place.pricing.adultKZT == 0
                ? AppLanguage.localized("price.free_entry")
                : place.demoPriceLine
            return String(
                format: AppLanguage.localized("assist.reply.place_line"),
                place.name,
                distance,
                price,
                place.detail
            )
        }
        let lines: [String] = [AppLanguage.localized(introKey), ""] + list + [""] + [AppLanguage.localized("assist.reply.map.footer")]
        return lines.joined(separator: "\n")
    }

    private static func matches(_ q: String, _ needles: [String]) -> Bool {
        needles.contains { q.contains($0) }
    }
}
