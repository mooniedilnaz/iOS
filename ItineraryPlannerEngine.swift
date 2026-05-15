//
//  ItineraryPlannerEngine.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import Foundation

enum ItineraryPlannerEngine {
    enum Theme: String {
        case romantic
        case friends
        case museum
        case mountain
        case park
        case theater
        case budget
        case general

        var summaryKey: String {
            "planner.summary.\(rawValue)"
        }
    }

    static func build(prompt: String, places: [Place]) -> ItineraryPlan {
        let theme = detectTheme(in: prompt)
        let day1 = dayBlocks(for: theme, dayIndex: 0, places: places)
        let day2 = dayBlocks(for: theme, dayIndex: 1, places: places)

        return ItineraryPlan(
            summary: AppLanguage.localized(theme.summaryKey),
            budgetHint: AppLanguage.localized("planner.mock.budget"),
            days: [
                ItineraryDay(id: UUID(), title: AppLanguage.localized("planner.day1"), blocks: day1),
                ItineraryDay(id: UUID(), title: AppLanguage.localized("planner.day2"), blocks: day2)
            ]
        )
    }

    static func chatReply(for prompt: String, places: [Place]) -> String {
        let plan = build(prompt: prompt, places: places)
        var lines = [
            plan.summary,
            "",
            plan.budgetHint,
            ""
        ]

        for day in plan.days {
            lines.append(day.title)
            for block in day.blocks {
                lines.append("• \(block.time) — \(block.title) (\(block.estimatedCost))")
            }
            lines.append("")
        }

        lines.append(AppLanguage.localized("assist.answer.planner_footer"))
        return lines.joined(separator: "\n")
    }

    static func isItineraryQuestion(_ raw: String) -> Bool {
        let q = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let needles = [
            "жоспар", "маршрут", "planner", "route", "plan", "itinerary",
            "2 күн", "2 days", "weekend", "демалыс", "саяхат", "күндік",
            "бағыт", "күн", "days", "trip", "сапар"
        ]
        return needles.contains { q.contains($0) }
    }

    private static func detectTheme(in prompt: String) -> Theme {
        let lower = prompt.lowercased()

        if lower.contains("date") || lower.contains("романт") || lower.contains("boyfriend")
            || lower.contains("кездесу") || lower.contains("кездес") {
            return .romantic
        }
        if lower.contains("friend") || lower.contains("достар") || lower.contains("фест")
            || lower.contains("дос") {
            return .friends
        }
        if lower.contains("museum") || lower.contains("музей") || lower.contains("көрме") {
            return .museum
        }
        if lower.contains("mountain") || lower.contains("тау") || lower.contains("шымбұлақ")
            || lower.contains("shymbulak") || lower.contains("медеу") || lower.contains("medeu")
            || lower.contains("көк төбе") || lower.contains("kok tobe") {
            return .mountain
        }
        if lower.contains("park") || lower.contains("бақ") || lower.contains("саябақ")
            || lower.contains("отбасы") || lower.contains("family") {
            return .park
        }
        if lower.contains("театр") || lower.contains("theater") || lower.contains("концерт")
            || lower.contains("concert") || lower.contains("опера") {
            return .theater
        }
        if lower.contains("budget") || lower.contains("арзан") || lower.contains("free")
            || lower.contains("тегін") {
            return .budget
        }
        return .general
    }

    private static func dayBlocks(for theme: Theme, dayIndex: Int, places: [Place]) -> [ItineraryBlock] {
        let specs: [(String, Int, String)]

        switch theme {
        case .romantic:
            specs = dayIndex == 0
                ? [("17:30", 4, "price.from_2500"), ("19:30", 15, "price.from_4000"), ("21:00", 11, "price.from_6000")]
                : [("11:00", 5, "price.from_1000"), ("18:00", 0, "price.from_3000")]
        case .friends:
            specs = dayIndex == 0
                ? [("14:00", 1, "price.free_entry"), ("17:00", 4, "price.from_2500"), ("19:00", 13, "price.from_8000")]
                : [("10:00", 9, "price.from_5000"), ("16:00", 12, "price.from_4000")]
        case .museum:
            specs = dayIndex == 0
                ? [("11:00", 6, "price.from_2000"), ("15:00", 7, "price.from_500")]
                : [("12:00", 8, "price.from_2000"), ("16:00", 10, "price.free_entry")]
        case .mountain:
            specs = dayIndex == 0
                ? [("09:00", 2, "price.from_2000"), ("12:00", 3, "price.from_5500"), ("17:00", 0, "price.from_3000")]
                : [("10:00", 9, "price.from_5000"), ("15:00", 5, "price.from_1000")]
        case .park:
            specs = dayIndex == 0
                ? [("10:00", 5, "price.from_1000"), ("13:00", 1, "price.free_entry"), ("16:00", 12, "price.from_4000")]
                : [("11:00", 7, "price.from_500"), ("17:00", 4, "price.from_2500")]
        case .theater:
            specs = dayIndex == 0
                ? [("19:00", 11, "price.from_6000"), ("21:00", 16, "price.from_5000")]
                : [("18:30", 14, "price.from_3500"), ("20:00", 13, "price.from_7000")]
        case .budget:
            specs = dayIndex == 0
                ? [("10:00", 10, "price.free_entry"), ("13:00", 4, "price.from_2500"), ("16:00", 1, "price.free_entry")]
                : [("11:00", 5, "price.from_1000"), ("14:00", 0, "price.from_3000")]
        case .general:
            specs = dayIndex == 0
                ? [("10:00", 5, "price.from_1000"), ("13:00", 7, "price.from_500"), ("16:00", 1, "price.free_entry"), ("19:30", 11, "price.from_6000")]
                : [("09:00", 2, "price.from_2000"), ("12:00", 3, "price.from_5500"), ("17:00", 0, "price.from_3000")]
        }

        return specs.compactMap { time, index, costKey in
            guard places.indices.contains(index) else { return nil }
            let place = places[index]
            return ItineraryBlock(
                id: UUID(),
                time: time,
                title: place.name,
                detail: place.detail,
                estimatedCost: AppLanguage.localized(costKey)
            )
        }
    }
}
