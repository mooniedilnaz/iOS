//
//  CardHeroImage.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import SwiftUI
import UIKit

struct CardHeroImage: View {
    var assetName: String?
    var imageURL: URL?
    var systemImageName: String
    var height: CGFloat? = 140
    var aspectRatio: CGFloat? = nil
    var cornerRadius: CGFloat = 0
    var fillsHorizontally: Bool = true

    var body: some View {
        Group {
            if let url = imageURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        placeholder
                    case let .success(image):
                        image.resizable().scaledToFill()
                    case .failure:
                        placeholder
                    @unknown default:
                        placeholder
                    }
                }
            } else if let asset = assetName, UIImage(named: asset) != nil {
                Image(asset)
                    .resizable()
                    .scaledToFill()
            } else {
                placeholder
            }
        }
        .frame(maxWidth: fillsHorizontally ? .infinity : nil)
        .frame(maxHeight: fillsHorizontally ? nil : .infinity)
        .modifier(HeroSizing(height: height, aspectRatio: aspectRatio))
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }

    private var placeholder: some View {
        let iconSize = (height ?? 140) * 0.28
        return ZStack {
            LinearGradient(
                colors: [TravelDiscoveryTheme.accent.opacity(0.85), TravelDiscoveryTheme.accentWarm.opacity(0.75)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Image(systemName: systemImageName)
                .font(.system(size: iconSize))
                .foregroundStyle(.white.opacity(0.35))
        }
    }
}

private struct HeroSizing: ViewModifier {
    let height: CGFloat?
    let aspectRatio: CGFloat?

    func body(content: Content) -> some View {
        if let aspectRatio {
            content.aspectRatio(aspectRatio, contentMode: .fill)
        } else {
            content.frame(height: height ?? 140)
        }
    }
}
