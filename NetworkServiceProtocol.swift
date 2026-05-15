//
//  NetworkServiceProtocol.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import Combine
import Foundation

protocol NetworkServiceProtocol {
    func login(email: String, password: String) -> AnyPublisher<UserProfile, NetworkError>
    func fetchFeed() -> AnyPublisher<[FeedItem], NetworkError>
    func fetchNearbyPlaces() -> AnyPublisher<[Place], NetworkError>
    func fetchAfisha() -> AnyPublisher<[EventPoster], NetworkError>
    func generateItinerary(prompt: String) -> AnyPublisher<ItineraryPlan, NetworkError>
}
