//
//  AfishaRemoteLoader.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import CryptoKit
import Foundation

enum AfishaRemoteLoader {
    private static let session: URLSession = {
        let c = URLSessionConfiguration.ephemeral
        c.timeoutIntervalForRequest = 18
        return URLSession(configuration: c)
    }()

    static func loadPostersForDisplay() async -> [EventPoster] {
        (try? await fetchKinoKzHomeCards()) ?? []
    }

    private static let kinoHomeURL = URL(string: "https://kino.kz/ru")!

    private static func fetchKinoKzHomeCards() async throws -> [EventPoster] {
        var request = URLRequest(url: kinoHomeURL)
        request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X)", forHTTPHeaderField: "User-Agent")
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse, (200 ... 299).contains(http.statusCode),
              let html = String(data: data, encoding: .utf8) else {
            throw URLError(.badServerResponse)
        }
        return parseKinoHomeHTML(html)
    }

    private static func parseKinoHomeHTML(_ html: String) -> [EventPoster] {
        let patterns = [
            #"<img class="_1aar5ie2" alt="([^"]*)" src="(https://cdn\.kino\.kz[^"]+)""#,
            #"alt="([^"]*)" src="(https://cdn\.kino\.kz/(?:movies|partners-events)[^"]+)""#
        ]
        for pattern in patterns {
            guard let regex = try? NSRegularExpression(pattern: pattern) else { continue }
            let ns = html as NSString
            var seen = Set<String>()
            var posters: [EventPoster] = []
            regex.enumerateMatches(in: html, range: NSRange(location: 0, length: ns.length)) { match, _, stop in
                guard let match, match.numberOfRanges == 3 else { return }
                let title = ns.substring(with: match.range(at: 1)).trimmingCharacters(in: .whitespacesAndNewlines)
                let src = ns.substring(with: match.range(at: 2))
                guard !title.isEmpty, let url = URL(string: src), seen.insert(title.lowercased()).inserted else { return }
                posters.append(
                    EventPoster(
                        id: stableUUID(from: "kino:\(title)|\(src)"),
                        title: title,
                        summary: AppLanguage.localized("afisha.kino.summary"),
                        dateLine: AppLanguage.localized("afisha.kino.date_line"),
                        venueLine: AppLanguage.localized("afisha.kino.venue_line"),
                        tag: AppLanguage.localized("afisha.tag.kino"),
                        systemImageName: "ticket.fill",
                        ticketPriceLine: AppLanguage.localized("afisha.price.from_2500"),
                        kind: .cinema,
                        imageURL: url,
                        trailerURL: trailerURL(fromPosterSrc: src)
                    )
                )
                if posters.count >= 12 { stop.pointee = true }
            }
            if !posters.isEmpty { return posters }
        }
        return []
    }

    private static func trailerURL(fromPosterSrc src: String) -> URL? {
        guard let regex = try? NSRegularExpression(pattern: #"cdn\.kino\.kz/movies/([^/]+)/"#),
              let match = regex.firstMatch(in: src, range: NSRange(src.startIndex..., in: src)),
              let slugRange = Range(match.range(at: 1), in: src) else { return nil }
        let slug = String(src[slugRange])
        return URL(string: "https://cdn.kino.kz/movies/\(slug)/MovieVideo1.mp4")
    }

    private static func stableUUID(from string: String) -> UUID {
        let digest = Insecure.MD5.hash(data: Data(string.utf8))
        let b = Array(digest)
        return UUID(uuid: (b[0], b[1], b[2], b[3], b[4], b[5], b[6], b[7], b[8], b[9], b[10], b[11], b[12], b[13], b[14], b[15]))
    }
}
