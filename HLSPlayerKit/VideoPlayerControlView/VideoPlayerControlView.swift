//
//  VideoPlayerControlView.swift
//  HLSPlayerKit
//
//  Created by Rajat Verma on 20/04/26.
//

import UIKit

final class VideoPlayerControlView: UIView {

    let playPauseButton = UIButton(type: .system)
    let backwardButton = UIButton(type: .system)
    let forwardButton = UIButton(type: .system)
    let slider = UISlider()
    let currentTimeLabel = UILabel()
    let durationLabel = UILabel()

    var onPlayPauseTapped: (() -> Void)?
    var onBackwardTapped: (() -> Void)?
    var onForwardTapped: (() -> Void)?
    var onSliderChanged: ((Float) -> Void)?
    var onSliderTouchDown: (() -> Void)?
    var onSliderTouchUp: ((Float) -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        backgroundColor = UIColor.black.withAlphaComponent(0.35)

        [playPauseButton, backwardButton, forwardButton, slider, currentTimeLabel, durationLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            addSubview($0)
        }

        playPauseButton.setImage(UIImage(systemName: "pause.fill"), for: .normal)
        backwardButton.setImage(UIImage(systemName: "gobackward.10"), for: .normal)
        forwardButton.setImage(UIImage(systemName: "goforward.10"), for: .normal)

        [playPauseButton, backwardButton, forwardButton].forEach {
            $0.tintColor = .white
        }

        slider.minimumTrackTintColor = .red
        slider.maximumTrackTintColor = .lightGray

        [currentTimeLabel, durationLabel].forEach {
            $0.textColor = .white
            $0.font = .systemFont(ofSize: 11, weight: .medium)
        }

        currentTimeLabel.text = "00:00"
        durationLabel.text = "00:00"

        NSLayoutConstraint.activate([
            backwardButton.centerXAnchor.constraint(equalTo: centerXAnchor, constant: -50),
            backwardButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            backwardButton.widthAnchor.constraint(equalToConstant: 34),
            backwardButton.heightAnchor.constraint(equalToConstant: 34),

            playPauseButton.centerXAnchor.constraint(equalTo: centerXAnchor),
            playPauseButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            playPauseButton.widthAnchor.constraint(equalToConstant: 40),
            playPauseButton.heightAnchor.constraint(equalToConstant: 40),

            forwardButton.centerXAnchor.constraint(equalTo: centerXAnchor, constant: 50),
            forwardButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            forwardButton.widthAnchor.constraint(equalToConstant: 34),
            forwardButton.heightAnchor.constraint(equalToConstant: 34),

            currentTimeLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            currentTimeLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8),

            durationLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            durationLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8),

            slider.leadingAnchor.constraint(equalTo: currentTimeLabel.trailingAnchor, constant: 8),
            slider.trailingAnchor.constraint(equalTo: durationLabel.leadingAnchor, constant: -8),
            slider.centerYAnchor.constraint(equalTo: currentTimeLabel.centerYAnchor)
        ])

        playPauseButton.addTarget(self, action: #selector(handlePlayPause), for: .touchUpInside)
        backwardButton.addTarget(self, action: #selector(handleBackward), for: .touchUpInside)
        forwardButton.addTarget(self, action: #selector(handleForward), for: .touchUpInside)

        slider.addTarget(self, action: #selector(handleSliderChanged), for: .valueChanged)
        slider.addTarget(self, action: #selector(handleSliderTouchDown), for: .touchDown)
        slider.addTarget(self, action: #selector(handleSliderTouchUp), for: [.touchUpInside, .touchUpOutside])
    }

    @objc private func handlePlayPause() {
        onPlayPauseTapped?()
    }

    @objc private func handleBackward() {
        onBackwardTapped?()
    }

    @objc private func handleForward() {
        onForwardTapped?()
    }

    @objc private func handleSliderChanged() {
        onSliderChanged?(slider.value)
    }

    @objc private func handleSliderTouchDown() {
        onSliderTouchDown?()
    }

    @objc private func handleSliderTouchUp() {
        onSliderTouchUp?(slider.value)
    }

    func updatePlayPauseIcon(isPlaying: Bool) {
        let imageName = isPlaying ? "pause.fill" : "play.fill"
        playPauseButton.setImage(UIImage(systemName: imageName), for: .normal)
    }
}
