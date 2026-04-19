//
//  HomeViewModel.swift
//  HLSPlayerKit
//
//  Created by Rajat Verma on 19/04/26.
//

import Foundation

final class HomeViewModel {
    
    private let service: VideoServiceProtocol
    
    private(set) var videos: [VideoItem] = [] {
            didSet { onReload?() }
        }
    
    var onReload: (() -> Void)?
    var onError: ((String) -> Void)?
    
    init(service: VideoServiceProtocol = MockVideoService()) {
        self.service = service
    }
    
    func fetchVideos() {
        service.fetchVideos { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let items):
                    self?.videos = items
                case .failure(let error):
                    self?.onError?(error.localizedDescription)
                }
            }
        }
    }
    
    func numberOfItems() -> Int {
        videos.count
    }
    
    func item(at index: Int) -> VideoItem {
        videos[index]
    }
}
