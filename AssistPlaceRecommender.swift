//
//  AssistPlaceRecommender.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import CoreLocation
import Foundation

enum AssistPlaceRecommender {
    /// Map pins only — same catalog as `fetchNearbyPlaces()`.
    static func reply(for question: String, places: [Place], userCoordinate: CLLocationCoordinate2D? = nil) -> String? {
        let q = question.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return nil }

        if ItineraryPlannerEngine.isItineraryQuestion(question) {
            return nil
        }

        if let named = lookupReply(question: question, places: places, userCoordinate: userCoordinate) {
            return named
        }
        if isEatQuestion(q) {
            return eatReply(places: places, userCoordinate: userCoordinate)
        }
        if isFreeQuestion(q) {
            return freeReply(places: places, userCoordinate: userCoordinate)
        }
        if isNearbyQuestion(q) {
            return nearbyReply(places: places, userCoordinate: userCoordinate)
        }
        if isWhereToGoQuestion(q) {
            return goReply(question: q, places: places, userCoordinate: userCoordinate)
        }
        if let category = categoryIntent(q) {
            return categoryReply(category: category, places: places, userCoordinate: userCoordinate)
        }
        return nil
    }


    static func lookupReply(question: String, places: [Place], userCoordinate: CLLocationCoordinate2D?) -> String? {
        let matches = matchingMapPlaces(question: question, in: places)
        guard !matches.isEmpty else { return nil }

        if matches.count == 1, let place = matches.first {
            return singlePlaceReply(place, userCoordinate: userCoordinate)
        }

        let sortedMatches = sorted(matches, userCoordinate: userCoordinate)
        return listReply(
            introKey: "assist.reply.lookup.intro",
            emptyKey: "assist.reply.go.empty",
            places: sortedMatches,
            userCoordinate: userCoordinate,
            footerKey: "assist.reply.map.footer"
        )
    }

    private static func matchingMapPlaces(question: String, in places: [Place]) -> [Place] {
        let q = question.lowercased()
        return places.filter { place in
            matchesPlace(place, in: q)
        }
    }

    private static func matchesPlace(_ place: Place, in q: String) -> Bool {
        let name = place.name.lowercased()
        if name.count >= 3, q.contains(name) { return true }

        for token in name.split(whereSeparator: { $0.isWhitespace || $0 == "·" || $0 == "-" }) {
            let word = String(token).lowercased()
            if word.count >= 4, q.contains(word) { return true }
        }

        let detail = place.detail.lowercased()
        for token in detail.split(whereSeparator: { $0.isWhitespace }) {
            let word = String(token).lowercased()
            if word.count >= 5, q.contains(word) { return true }
        }

        return placeSearchAliases(place).contains { alias in
            alias.count >= 3 && q.contains(alias)
        }
    }

    private static func placeSearchAliases(_ place: Place) -> [String] {
        guard let asset = place.heroAssetName else { return [] }
        switch asset {
        case "kok_tobe": return ["kok tobe", "көк төбе", "кок тобе", "коктобе"]
        case "medeu": return ["medeu", "медеу", "медео", "мұз айдыны"]
        case "shymbulak": return ["shymbulak", "шымбұлақ", "шымбулак", "ski"]
        case "arbat": return ["arbat", "арбат"]
        case "bot_sad": return ["botanical", "ботаника", "ботсад", "bot sad"]
        case "president_park": return [
            "president park", "first president", "президент", "президент бағы",
            "бірінші президент", "бірінші президент бағы", "парк первого"
        ]
        case "museum_art": return ["arts museum", "өнер музейі", "museum of arts"]
        case "central_museum": return ["central museum", "орталық музей"]
        case "kasteev_museum": return ["kasteev", "қастеев", "кастеев"]
        case "bao": return ["big almaty", "бақ", "bao", "большое алматинское"]
        case "monument": return ["independence", "тәуелсіздік", "независимости", "монумент"]
        case "opera_ballet": return ["abay opera", "абай опера", "опера", "балет"]
        case "circus": return ["circus", "цирк", "циркі"]
        case "republic_palace": return ["republic palace", "республика", "дворец"]
        case "zhambyl": return ["philharmonic", "филармония", "жамбыл", "zhambyl"]
        case "cafe": return ["afisha cafe", "афиша кафе"]
        case "jazz": return ["everjazz", "ever jazz", "джаз"]
        default: return []
        }
    }

    private static func singlePlaceReply(_ place: Place, userCoordinate: CLLocationCoordinate2D?) -> String {
        let distance = DistanceFormatting.formattedNearAlmaty(from: userCoordinate, to: place)
        let price = place.pricing.adultKZT == 0
            ? AppLanguage.localized("price.free_entry")
            : place.demoPriceLine
        let category = AppLanguage.localized("place.category.\(place.category.rawValue)")

        return String(
            format: AppLanguage.localized("assist.reply.place_detail"),
            place.name,
            category,
            distance,
            price,
            place.detail,
            AppLanguage.localized("assist.reply.map.footer")
        )
    }


    private static func isEatQuestion(_ q: String) -> Bool {
        matches(
            q,
            [
                "eat", "food", "кушать", "поесть", "еш", "тамақ", "тамак",
                "ресторан", "restaurant", "кафе", "cafe", "coffee", "кофе",
                "қайда жей", "где поесть", "где покушать", "lunch", "dinner",
                "түскі", "кешкі ас", "обед", "ужин", "тамақтан"
            ]
        )
    }

    private static func isFreeQuestion(_ q: String) -> Bool {
        matches(q, ["free", "тегін", "бесплат", "бесплатн", "0 ₸"])
    }

    private static func isNearbyQuestion(_ q: String) -> Bool {
        matches(
            q,
            [
                "nearby", "near me", "close", "ближайш", "рядом", "маңай",
                "маңдағы", "жақын", "closest", "around me", "қасында", "карта"
            ]
        )
    }

    private static func isWhereToGoQuestion(_ q: String) -> Bool {
        if isEatQuestion(q) { return false }
        return matches(
            q,
            [
                "where can i go", "where to go", "what to visit", "куда сходить",
                "куда пойти", "куда можно", "что посмотреть", "қайда баруға",
                "қайда барсам", "не істеу", "что делать", "visit", "сходить",
                "пойти", "бару", "көретін", "attraction", "места", "орын",
                "places", "қайда", "куда", "точк", "пин", "pin"
            ]
        )
    }

    private static func categoryIntent(_ q: String) -> PlaceCategory? {
        if matches(q, ["museum", "музей", "көрме"]) { return .museum }
        if matches(q, ["park", "бақ", "саябақ", "garden", "ботан"]) { return .park }
        if matches(q, ["mountain", "тау", "ski", "шаңғы"]) { return .mountain }
        if matches(q, ["theater", "театр", "опera", "концерт", "цирк", "circus"]) { return .theater }
        if matches(q, ["cafe", "кафе", "coffee", "кофе"]) { return .cafe }
        if matches(q, ["monument", "монумент", "памятник"]) { return .monument }
        return nil
    }


    private static func eatReply(places: [Place], userCoordinate: CLLocationCoordinate2D?) -> String {
        let cafes = sorted(
            places.filter { $0.category == .cafe },
            userCoordinate: userCoordinate
        )
        return listReply(
            introKey: "assist.reply.eat.intro",
            emptyKey: "assist.reply.eat.empty",
            places: cafes,
            userCoordinate: userCoordinate,
            footerKey: "assist.reply.eat.footer"
        )
    }

    private static func freeReply(places: [Place], userCoordinate: CLLocationCoordinate2D?) -> String {
        let free = sorted(
            places.filter { $0.pricing.adultKZT == 0 },
            userCoordinate: userCoordinate
        )
        return listReply(
            introKey: "assist.reply.free.intro",
            emptyKey: "assist.reply.free.empty",
            places: free,
            userCoordinate: userCoordinate,
            footerKey: "assist.reply.free.footer"
        )
    }

    private static func nearbyReply(places: [Place], userCoordinate: CLLocationCoordinate2D?) -> String {
        let nearest = sorted(places, userCoordinate: userCoordinate).prefix(6)
        return listReply(
            introKey: "assist.reply.nearby.intro",
            emptyKey: "assist.reply.nearby.empty",
            places: Array(nearest),
            userCoordinate: userCoordinate,
            footerKey: "assist.reply.map.footer"
        )
    }

    private static func categoryReply(
        category: PlaceCategory,
        places: [Place],
        userCoordinate: CLLocationCoordinate2D?
    ) -> String {
        let picks = sorted(places.filter { $0.category == category }, userCoordinate: userCoordinate)
        return listReply(
            introKey: "assist.reply.map_category.intro",
            emptyKey: "assist.reply.go.empty",
            places: picks,
            userCoordinate: userCoordinate,
            footerKey: "assist.reply.map.footer"
        )
    }

    private static func goReply(question: String, places: [Place], userCoordinate: CLLocationCoordinate2D?) -> String {
        let q = question.lowercased()
        let filtered: [Place]

        if matches(q, ["museum", "музей", "көрме", "exhibition"]) {
            filtered = places.filter { $0.category == .museum }
        } else if matches(q, ["park", "бақ", "саябақ", "garden", "ботан"]) {
            filtered = places.filter { $0.category == .park }
        } else if matches(q, ["mountain", "тау", "медеу", "medeu", "көк төбе", "kok tobe", "шымбұлақ"]) {
            filtered = places.filter { $0.category == .mountain }
        } else if matches(q, ["theater", "театр", "опера", "concert", "концерт", "цирк"]) {
            filtered = places.filter { $0.category == .theater }
        } else if matches(q, ["free", "тегін", "бесплат"]) {
            filtered = places.filter { $0.pricing.adultKZT == 0 }
        } else {
            filtered = places
        }

        let picks = sorted(filtered, userCoordinate: userCoordinate)
        return listReply(
            introKey: "assist.reply.go.intro",
            emptyKey: "assist.reply.go.empty",
            places: Array(picks.prefix(8)),
            userCoordinate: userCoordinate,
            footerKey: "assist.reply.map.footer"
        )
    }


    private static func listReply(
        introKey: String,
        emptyKey: String,
        places: [Place],
        userCoordinate: CLLocationCoordinate2D?,
        footerKey: String
    ) -> String {
        guard !places.isEmpty else { return AppLanguage.localized(emptyKey) }

        var lines = [AppLanguage.localized(introKey), ""]
        for place in places {
            lines.append(placeLine(place, userCoordinate: userCoordinate))
        }
        lines.append("")
        lines.append(AppLanguage.localized(footerKey))
        return lines.joined(separator: "\n")
    }

    private static func placeLine(_ place: Place, userCoordinate: CLLocationCoordinate2D?) -> String {
        let distance = DistanceFormatting.formattedNearAlmaty(from: userCoordinate, to: place)
        let price = place.pricing.adultKZT == 0
            ? AppLanguage.localized("price.free_entry")
            : place.demoPriceLine
        let category = AppLanguage.localized("place.category.\(place.category.rawValue)")
        return String(
            format: AppLanguage.localized("assist.reply.map_place_line"),
            place.name,
            category,
            distance,
            price,
            place.detail
        )
    }

    private static func sorted(_ places: [Place], userCoordinate: CLLocationCoordinate2D?) -> [Place] {
        places.sorted {
            DistanceFormatting.metersNearAlmaty(from: userCoordinate, to: $0)
                < DistanceFormatting.metersNearAlmaty(from: userCoordinate, to: $1)
        }
    }

    private static func matches(_ q: String, _ needles: [String]) -> Bool {
        needles.contains { q.contains($0) }
    }
}
