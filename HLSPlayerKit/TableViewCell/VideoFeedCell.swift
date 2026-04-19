//
//  VideoFeedCell.swift
//  HLSPlayerKit
//
//  Created by Rajat Verma on 19/04/26.
//


import UIKit
import AVFoundation

final class VideoFeedCell: UITableViewCell {

    static let reuseIdentifier = "VideoFeedCell"

    let playerView = PlayerContainerView()
    let controlView = VideoPlayerControlView()

    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let activityIndicator = UIActivityIndicatorView(style: .large)

    private(set) var player: AVPlayer?
    private var timeObserver: Any?
    private var timeControlObserver: NSKeyValueObservation?
    private var isSeeking = false

    var onPlayPauseTapped: (() -> Void)?
    var onBackwardTapped: (() -> Void)?
    var onForwardTapped: (() -> Void)?
    var onSeekToProgress: ((Float) -> Void)?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
        bindControls()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
        bindControls()
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        removeTimeObserver()
        removeTimeControlObserver()
        playerView.player = nil
        player = nil
        controlView.slider.value = 0
        controlView.currentTimeLabel.text = "00:00"
        controlView.durationLabel.text = "00:00"
        controlView.updatePlayPauseIcon(isPlaying: false)
        hideLoader()
    }

    private func setupUI() {
        selectionStyle = .none
        backgroundColor = .white

        playerView.translatesAutoresizingMaskIntoConstraints = false
        playerView.configure()

        controlView.translatesAutoresizingMaskIntoConstraints = false

        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.hidesWhenStopped = true
        activityIndicator.color = .white

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = .boldSystemFont(ofSize: 16)
        titleLabel.numberOfLines = 2

        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.font = .systemFont(ofSize: 13)
        subtitleLabel.textColor = .darkGray
        subtitleLabel.numberOfLines = 2

        contentView.addSubview(playerView)
        playerView.addSubview(controlView)
        playerView.addSubview(activityIndicator)
        contentView.addSubview(titleLabel)
        contentView.addSubview(subtitleLabel)

        NSLayoutConstraint.activate([
            playerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            playerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            playerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            playerView.heightAnchor.constraint(equalTo: contentView.widthAnchor, multiplier: 9.0 / 16.0),

            controlView.leadingAnchor.constraint(equalTo: playerView.leadingAnchor),
            controlView.trailingAnchor.constraint(equalTo: playerView.trailingAnchor),
            controlView.bottomAnchor.constraint(equalTo: playerView.bottomAnchor),
            controlView.heightAnchor.constraint(equalToConstant: 90),

            activityIndicator.centerXAnchor.constraint(equalTo: playerView.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: playerView.centerYAnchor),

            titleLabel.topAnchor.constraint(equalTo: playerView.bottomAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            subtitleLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16)
        ])
    }

    private func bindControls() {
        controlView.onPlayPauseTapped = { [weak self] in
            self?.onPlayPauseTapped?()
        }

        controlView.onBackwardTapped = { [weak self] in
            self?.onBackwardTapped?()
        }

        controlView.onForwardTapped = { [weak self] in
            self?.onForwardTapped?()
        }

        controlView.onSliderTouchDown = { [weak self] in
            self?.isSeeking = true
        }

        controlView.onSliderTouchUp = { [weak self] value in
            self?.isSeeking = false
            self?.onSeekToProgress?(value)
        }
    }

    func configure(with item: VideoItem) {
        titleLabel.text = item.title
        subtitleLabel.text = "\(item.channelName) • \(item.viewsText) • \(item.postedText)"
    }

    func attachPlayer(_ player: AVPlayer) {
        self.player = player
        playerView.player = player
        addPeriodicTimeObserver()
        observeTimeControlStatus()
    }

    func updatePlayPauseUI(isPlaying: Bool) {
        controlView.updatePlayPauseIcon(isPlaying: isPlaying)
    }

    func showLoader() {
        activityIndicator.startAnimating()
    }

    func hideLoader() {
        activityIndicator.stopAnimating()
    }

    private func observeTimeControlStatus() {
        guard let player = player else { return }

        removeTimeControlObserver()

        timeControlObserver = player.observe(\.timeControlStatus, options: [.new, .initial]) { [weak self] player, _ in
            DispatchQueue.main.async {
                switch player.timeControlStatus {
                case .waitingToPlayAtSpecifiedRate:
                    self?.showLoader()
                case .playing:
                    self?.hideLoader()
                case .paused:
                    self?.hideLoader()
                @unknown default:
                    self?.hideLoader()
                }
            }
        }
    }

    private func removeTimeControlObserver() {
        timeControlObserver = nil
    }

    private func addPeriodicTimeObserver() {
        guard let player = player else { return }
        removeTimeObserver()

        let interval = CMTime(seconds: 0.3, preferredTimescale: CMTimeScale(NSEC_PER_SEC))

        timeObserver = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            guard let self = self,
                  let item = player.currentItem else { return }

            let durationSeconds = item.duration.seconds
            let currentSeconds = time.seconds

            guard durationSeconds.isFinite, durationSeconds > 0 else { return }

            if !self.isSeeking {
                self.controlView.slider.value = Float(currentSeconds / durationSeconds)
            }

            self.controlView.currentTimeLabel.text = Self.formatTime(currentSeconds)
            self.controlView.durationLabel.text = Self.formatTime(durationSeconds)
        }
    }

    private func removeTimeObserver() {
        if let observer = timeObserver, let player = player {
            player.removeTimeObserver(observer)
            timeObserver = nil
        }
    }

    private static func formatTime(_ seconds: Double) -> String {
        guard seconds.isFinite else { return "00:00" }
        let total = Int(seconds)
        let mins = total / 60
        let secs = total % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}
