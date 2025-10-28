//
//  BookmarksViewController.swift
//  PicsumBrowser
//
//  Created by macbook on 25/10/25.
//

import UIKit

final class BookmarksViewController: UIViewController {
    private let viewModel: PhotoListViewModel
    private let tableView = UITableView()
    private let emptyStateView = UIView()
    private let messageLabel = UILabel()
    private let emojiLabel = UILabel()
    private let refreshControl = UIRefreshControl()

    init(viewModel: PhotoListViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
        title = "Bookmarks"
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupTableView()
        setupEmptyState()
        setupBinding()
        updateEmptyState()
    }

    private func setupTableView() {
        tableView.register(PhotoListCell.self, forCellReuseIdentifier: PhotoListCell.reuseID)
        tableView.dataSource = self
        tableView.separatorStyle = .none

        refreshControl.addTarget(self, action: #selector(refreshBookmarks), for: .valueChanged)
        tableView.refreshControl = refreshControl

        view.addSubview(tableView)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor)
        ])
    }

    @objc private func refreshBookmarks() {
        viewModel.fetchInitialPhotos()
        refreshControl.endRefreshing()
        tableView.reloadData()
        updateEmptyState()
    }

    private func setupEmptyState() {
        emptyStateView.isHidden = true
        emojiLabel.text = "⭐️"
        emojiLabel.font = .systemFont(ofSize: 48)
        emojiLabel.textAlignment = .center

        messageLabel.text = "No bookmarks yet.\nGo to the List tab and add some photos!"
        messageLabel.font = .systemFont(ofSize: 16, weight: .medium)
        messageLabel.textColor = .secondaryLabel
        messageLabel.numberOfLines = 0
        messageLabel.textAlignment = .center

        let stack = UIStackView(arrangedSubviews: [emojiLabel, messageLabel])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 8

        emptyStateView.addSubview(stack)
        view.addSubview(emptyStateView)

        stack.translatesAutoresizingMaskIntoConstraints = false
        emptyStateView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            emptyStateView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stack.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: emptyStateView.centerYAnchor),
            stack.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.8)
        ])
    }

    private func setupBinding() {
        viewModel.onBookmarkChanged = { [weak self] in
            self?.tableView.reloadData()
            self?.updateEmptyState()
        }
        let oldOnUpdate = viewModel.onUpdate
        viewModel.onUpdate = { [weak self] in
            oldOnUpdate?()
            self?.tableView.reloadData()
            self?.updateEmptyState()
        }
    }

    private func updateEmptyState() {
        let isEmpty = viewModel.bookmarkedPhotos.isEmpty
        emptyStateView.isHidden = !isEmpty
        tableView.isHidden = isEmpty
    }
}

extension BookmarksViewController: UITableViewDataSource {
    func tableView(_ tv: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.bookmarkedPhotos.count
    }

    func tableView(_ tv: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard indexPath.row < viewModel.bookmarkedPhotos.count else { return UITableViewCell() }
        let cell = tv.dequeueReusableCell(withIdentifier: PhotoListCell.reuseID, for: indexPath) as! PhotoListCell
        let photo = viewModel.bookmarkedPhotos[indexPath.row]
        cell.configure(with: photo, isBookmarked: true) {
            self.viewModel.toggleBookmark(for: photo)
        }
        return cell
    }
}
