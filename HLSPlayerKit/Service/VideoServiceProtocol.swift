//
//  VideoServiceProtocol.swift
//  HLSPlayerKit
//
//  Created by Rajat Verma on 19/04/26.
//

import Foundation

protocol VideoServiceProtocol {
    func fetchVideos(completion: @escaping (Result<[VideoItem], Error>) -> Void)
}
