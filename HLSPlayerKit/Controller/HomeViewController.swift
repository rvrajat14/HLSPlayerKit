//
//  ViewController.swift
//  HLSPlayerKit
//
//  Created by Rajat Verma on 18/04/26.
//

import UIKit

final class HomeViewController: UIViewController {

    private let tableView = UITableView()
    private let viewModel = HomeViewModel()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        bindViewModel()
        viewModel.fetchVideos()
    }

    deinit {
        FeedPlayerManager.shared.clearAll()
    }

    private func setupUI() {
        title = "Home"
        view.backgroundColor = .white

        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.register(VideoFeedCell.self, forCellReuseIdentifier: VideoFeedCell.reuseIdentifier)

        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func bindViewModel() {
        viewModel.onReload = { [weak self] in
            self?.tableView.reloadData()
            self?.autoplayMostVisibleCell()
        }
    }

    private func autoplayMostVisibleCell() {
        guard let visibleRows = tableView.indexPathsForVisibleRows, !visibleRows.isEmpty else { return }

        let visibleCells = visibleRows.compactMap { indexPath -> (IndexPath, CGFloat)? in
            let rect = tableView.rectForRow(at: indexPath)
            let visibleRect = rect.intersection(tableView.bounds)
            return (indexPath, visibleRect.height)
        }

        guard let mostVisible = visibleCells.max(by: { $0.1 < $1.1 }) else { return }
        playVideo(at: mostVisible.0)
    }

    private func playVideo(at indexPath: IndexPath) {
        let item = viewModel.item(at: indexPath.row)
        FeedPlayerManager.shared.play(item: item)

        if let cell = tableView.cellForRow(at: indexPath) as? VideoFeedCell {
            let player = FeedPlayerManager.shared.player(for: item)
            cell.attachPlayer(player)
            cell.updatePlayPauseUI(isPlaying: true)
        }
    }
}


extension HomeViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.numberOfItems()
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let item = viewModel.item(at: indexPath.row)
        let cell = tableView.dequeueReusableCell(withIdentifier: VideoFeedCell.reuseIdentifier, for: indexPath) as! VideoFeedCell

        cell.configure(with: item)

        let player = FeedPlayerManager.shared.player(for: item)
        cell.attachPlayer(player)
        cell.updatePlayPauseUI(isPlaying: FeedPlayerManager.shared.isPlaying(item: item))

        cell.onPlayPauseTapped = { [weak self] in
            guard let self else { return }
            cell.showLoader()
            let isPlaying = FeedPlayerManager.shared.togglePlayPause(for: item)
            cell.updatePlayPauseUI(isPlaying: isPlaying)
        }

        cell.onBackwardTapped = {
            cell.showLoader()
            FeedPlayerManager.shared.seek(for: item, by: -10)
        }

        cell.onForwardTapped = {
            cell.showLoader()
            FeedPlayerManager.shared.seek(for: item, by: 10)
        }

        cell.onSeekToProgress = { progress in
            cell.showLoader()
            FeedPlayerManager.shared.seek(for: item, to: progress)
        }


        return cell
    }

    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        autoplayMostVisibleCell()
    }

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        if !decelerate {
            autoplayMostVisibleCell()
        }
    }
}
