//
//  FeedPlayerManager.swift
//  HLSPlayerKit
//
//  Created by Rajat Verma on 19/04/26.
//

import Foundation
import AVFoundation

final class FeedPlayerManager {

    static let shared = FeedPlayerManager()

    private var players: [String: AVPlayer] = [:]
    private var currentPlayingID: String?

    private init() {}

    func player(for item: VideoItem) -> AVPlayer {
        if let player = players[item.id] {
            return player
        }

        let player = AVPlayer(url: item.hlsURL)
        players[item.id] = player
        return player
    }

    func play(item: VideoItem) {
        stopCurrent()
        let player = player(for: item)
        currentPlayingID = item.id
        player.play()
    }

    func togglePlayPause(for item: VideoItem) -> Bool {
        let player = player(for: item)

        if player.timeControlStatus == .playing {
            player.pause()
            if currentPlayingID == item.id {
                currentPlayingID = nil
            }
            return false
        } else {
            stopCurrent()
            currentPlayingID = item.id
            player.play()
            return true
        }
    }

    func seek(for item: VideoItem, by seconds: Double) {
        let player = player(for: item)
        let current = player.currentTime().seconds
        let target = max(current + seconds, 0)
        let time = CMTime(seconds: target, preferredTimescale: 600)

        player.pause()
        player.seek(
            to: time,
            toleranceBefore: CMTime(seconds: 0.2, preferredTimescale: 600),
            toleranceAfter: CMTime(seconds: 0.2, preferredTimescale: 600)
        ) { _ in
            player.play()
        }
    }

    func seek(for item: VideoItem, to progress: Float) {
        let player = player(for: item)

        guard let duration = player.currentItem?.duration.seconds,
              duration.isFinite else { return }

        let target = Double(progress) * duration
        let time = CMTime(seconds: target, preferredTimescale: 600)

        player.pause()
        player.seek(
            to: time,
            toleranceBefore: CMTime(seconds: 0.2, preferredTimescale: 600),
            toleranceAfter: CMTime(seconds: 0.2, preferredTimescale: 600)
        ) { _ in
            player.play()
        }
    }


    func isPlaying(item: VideoItem) -> Bool {
        let player = player(for: item)
        return player.timeControlStatus == .playing
    }

    func stopCurrent() {
        guard let currentPlayingID else { return }
        players[currentPlayingID]?.pause()
        self.currentPlayingID = nil
    }

    func clearAll() {
        players.values.forEach { $0.pause() }
        players.removeAll()
        currentPlayingID = nil
    }
}
