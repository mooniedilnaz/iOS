//
//  Models.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import Foundation

enum PlaceCategory: String, Codable, CaseIterable, Hashable {
    case cafe
    case restaurant
    case museum
    case mountain
    case park
    case theater
    case monument

    var systemImageName: String {
        switch self {
        case .cafe: "cup.and.saucer.fill"
        case .restaurant: "fork.knife"
        case .museum: "building.columns.fill"
        case .mountain: "mountain.2.fill"
        case .park: "leaf.fill"
        case .theater: "theatermasks.fill"
        case .monument: "flag.fill"
        }
    }
}

struct PlacePricing: Codable, Hashable {
    var adultKZT: Int
    var studentKZT: Int?

    var isFreeEntry: Bool { adultKZT == 0 }

    var filterAmountKZT: Int {
        if isFreeEntry { return 0 }
        return studentKZT ?? adultKZT
    }
}

enum PriceFormatting {
    static func line(for pricing: PlacePricing) -> String {
        if pricing.isFreeEntry {
            return AppLanguage.localized("price.free_entry")
        }
        let adult = formattedAmount(pricing.adultKZT)
        if let student = pricing.studentKZT {
            let studentText = formattedAmount(student)
            return String(
                format: AppLanguage.localized("price.adult_student_line"),
                adult,
                studentText
            )
        }
        return String(format: AppLanguage.localized("price.from_amount"), pricing.adultKZT)
    }

    private static func formattedAmount(_ amount: Int) -> String {
        String(format: AppLanguage.localized("price.amount_kzt"), amount)
    }
}

struct Place: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var detail: String
    var latitude: Double
    var longitude: Double
    var category: PlaceCategory
    var city: String
    var pricing: PlacePricing
    var heroAssetName: String? = nil

    var demoPriceLine: String {
        PriceFormatting.line(for: pricing)
    }
}

enum MapPriceFilter: String, CaseIterable, Identifiable {
    case all
    case free
    case under1000
    case under3000
    case student

    var id: String { rawValue }

    var titleKey: String {
        switch self {
        case .all: "map.filter.all"
        case .free: "map.filter.free"
        case .under1000: "map.filter.under_1000"
        case .under3000: "map.filter.under_3000"
        case .student: "map.filter.student"
        }
    }
}

struct FeedItem: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var creator: String
    var caption: String
    var priceLine: String?
    var detailDescription: String?
    var systemImageName: String
    var relatedPlaceIDs: [UUID]
    var detectedCategories: [PlaceCategory]
    var ratingLine: String?
    var durationLine: String?
    var heroAssetName: String? = nil
}

struct UserProfile: Identifiable, Codable, Hashable {
    let id: UUID
    var displayName: String
    var email: String
    var countriesVisited: Int
    var savedPlaceCount: Int
    var placesVisitedInAlmaty: Int
}

struct Trip: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var destination: String
    var startDate: Date
    var placeIDs: [UUID]
}

struct ItineraryBlock: Identifiable, Codable, Hashable {
    let id: UUID
    var time: String
    var title: String
    var detail: String
    var estimatedCost: String
}

struct ItineraryDay: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var blocks: [ItineraryBlock]
}

struct ItineraryPlan: Codable, Hashable {
    var summary: String
    var budgetHint: String
    var days: [ItineraryDay]
}

enum AfishaEventKind: String, Codable, CaseIterable, Hashable {
    case cinema
    case concert
    case opera
    case theater
    case show
}

struct EventPoster: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var summary: String
    var dateLine: String
    var venueLine: String
    var tag: String?
    var systemImageName: String
    var ticketPriceLine: String?
    var kind: AfishaEventKind
    var imageURL: URL? = nil
    var trailerURL: URL? = nil
    var heroAssetName: String? = nil
}

enum AfishaFilter: String, CaseIterable, Identifiable {
    case all
    case cinema
    case concert
    case opera
    case theater
    case show

    var id: String { rawValue }

    var titleKey: String {
        switch self {
        case .all: "afisha.filter.all"
        case .cinema: "afisha.filter.cinema"
        case .concert: "afisha.filter.concert"
        case .opera: "afisha.filter.opera"
        case .theater: "afisha.filter.theater"
        case .show: "afisha.filter.show"
        }
    }

    func matches(_ kind: AfishaEventKind) -> Bool {
        switch self {
        case .all: true
        case .cinema: kind == .cinema
        case .concert: kind == .concert
        case .opera: kind == .opera
        case .theater: kind == .theater
        case .show: kind == .show
        }
    }
}
