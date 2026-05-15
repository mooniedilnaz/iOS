//
//  TrailerPlayerView.swift
//  WanderMap
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import AVKit
import SwiftUI

struct TrailerPlayerView: View {
    let url: URL
    @State private var player: AVPlayer?

    var body: some View {
        VideoPlayer(player: player)
            .frame(maxWidth: .infinity)
            .aspectRatio(16 / 9, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .onAppear {
                let item = AVPlayer(url: url)
                player = item
            }
            .onDisappear {
                player?.pause()
                player = nil
            }
    }
}
