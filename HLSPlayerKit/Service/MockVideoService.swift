//
//  MockVideoService.swift
//  HLSPlayerKit
//
//  Created by Rajat Verma on 19/04/26.
//

import Foundation

final class MockVideoService: VideoServiceProtocol {
    
    // Mock HLS data. Replace with API response later.
    func fetchVideos(completion: @escaping (Result<[VideoItem], Error>) -> Void) {
        let items = [
            VideoItem(
                id: "1",
                title: "Beautiful Nature Stream",
                channelName: "Nature Channel",
                viewsText: "1.2M views",
                postedText: "2 days ago",
                thumbnailURL: nil,
                hlsURL: URL(string: "https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8")!
            ),
            VideoItem(
                id: "2",
                title: "City Timelapse in 4K",
                channelName: "Urban Lens",
                viewsText: "854K views",
                postedText: "1 week ago",
                thumbnailURL: nil,
                hlsURL: URL(string: "https://test-streams.mux.dev/test_001/stream.m3u8")!
            ),
            VideoItem(
                id: "3",
                title: "Travel Vlog Highlights",
                channelName: "Travel Stories",
                viewsText: "412K views",
                postedText: "3 days ago",
                thumbnailURL: nil,
                hlsURL: URL(string: "https://test-streams.mux.dev/dai-discontinuity-deltatre/manifest.m3u8")!
            )
        ]
        
        completion(.success(items))
    }
}
