//
//  UserSessionStore.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//


import Combine
import Foundation

@MainActor
final class UserSessionStore: ObservableObject, UserSessionProtocol {
    @Published private(set) var currentProfile: UserProfile?

    func signIn(_ profile: UserProfile) {
        currentProfile = profile
    }

    func signOut() {
        currentProfile = nil
    }
}
