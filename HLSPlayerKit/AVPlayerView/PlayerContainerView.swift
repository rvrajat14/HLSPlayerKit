//
//  PlayerContainerView.swift
//  HLSPlayerKit
//
//  Created by Rajat Verma on 19/04/26.
//

import UIKit
import AVFoundation

final class PlayerContainerView: UIView {
    
    override class var layerClass: AnyClass {
        AVPlayerLayer.self
    }
    
    var playerLayer: AVPlayerLayer {
        layer as! AVPlayerLayer
    }
    
    var player: AVPlayer? {
        get { playerLayer.player }
        set { playerLayer.player = newValue }
    }
    
    func configure() {
        playerLayer.videoGravity = .resizeAspectFill
        clipsToBounds = true
    }
}

