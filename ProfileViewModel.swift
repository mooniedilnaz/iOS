//
//  ProfileViewModel.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import Combine
import Foundation

@MainActor
final class ProfileViewModel: ObservableObject {
    private let session: UserSessionProtocol

    init(session: UserSessionProtocol) {
        self.session = session
    }

    var profile: UserProfile? { session.currentProfile }

    func signOut() {
        session.signOut()
    }
}
