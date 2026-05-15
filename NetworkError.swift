//
//  NetworkError.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import Foundation

enum NetworkError: Error, Equatable {
    case unauthorized
    case invalidResponse
    case decodingFailed
}
