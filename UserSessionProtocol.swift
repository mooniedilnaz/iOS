//
//  UserSessionProtocol.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//


import Foundation

protocol UserSessionProtocol: AnyObject {
    var currentProfile: UserProfile? { get }
    func signIn(_ profile: UserProfile)
    func signOut()
}
