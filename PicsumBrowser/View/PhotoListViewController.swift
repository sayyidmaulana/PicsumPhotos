//
//  PhotoListViewController.swift
//  PicsumBrowser
//
//  Created by macbook on 25/10/25.
//

import UIKit

final class PhotoListViewController: UIViewController {
    private let tableView = UITableView()
    private let viewModel: PhotoListViewModel
    private let spinner = UIActivityIndicatorView(style: .large)
    private let footerSpinner = UIActivityIndicatorView(style: .medium)
    private let refreshControl = UIRefreshControl()

    init(viewModel: PhotoListViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
        title = "List"
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        showLoadingShimmer()
        setupTableView()
        setupSpinners()
        setupBindings()
        viewModel.fetchInitialPhotos()
    }

    private func setupTableView() {
        tableView.register(PhotoListCell.self, forCellReuseIdentifier: PhotoListCell.reuseID)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.separatorStyle = .none
        tableView.tableFooterView = footerSpinner

        refreshControl.addTarget(self, action: #selector(refreshPulled), for: .valueChanged)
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

    @objc private func refreshPulled() {
        viewModel.fetchInitialPhotos()
    }

    private func setupSpinners() {
        spinner.hidesWhenStopped = true
        footerSpinner.hidesWhenStopped = true

        view.addSubview(spinner)
        spinner.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            spinner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        spinner.startAnimating()
    }

    private func setupBindings() {
        viewModel.onUpdate = { [weak self] in
            guard let self else { return }
            self.spinner.stopAnimating()
            self.footerSpinner.stopAnimating()
            self.refreshControl.endRefreshing()
            self.tableView.reloadData()
            self.hideLoadingShimmer()
        }

        viewModel.onError = { [weak self] msg in
            guard let self else { return }
            self.spinner.stopAnimating()
            self.footerSpinner.stopAnimating()
            self.refreshControl.endRefreshing()
            self.hideLoadingShimmer()
            let alert = UIAlertController(title: "Error", message: msg, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            self.present(alert, animated: true)
        }

        viewModel.onBookmarkChanged = { [weak self] in
            self?.tableView.reloadData()
        }
    }
    
    private var shimmerViews: [ShimmerView] = []

    private func showLoadingShimmer() {
        shimmerViews.forEach { $0.removeFromSuperview() }
        shimmerViews.removeAll()

        for i in 0..<6 {
            let yOffset = CGFloat(i) * 220.0
            let shimmer = ShimmerView(frame: CGRect(x: 16, y: yOffset + 100, width: view.frame.width - 32, height: 200))
            shimmer.startShimmering()
            view.addSubview(shimmer)
            shimmerViews.append(shimmer)
        }
    }

    private func hideLoadingShimmer() {
        shimmerViews.forEach { view in
            view.stopShimmering()
            view.removeFromSuperview()
        }
        shimmerViews.removeAll()
    }
}

extension PhotoListViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tv: UITableView, numberOfRowsInSection section: Int) -> Int { viewModel.photos.count }

    func tableView(_ tv: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard indexPath.row < viewModel.photos.count else {
            return UITableViewCell()
        }
        let cell = tv.dequeueReusableCell(withIdentifier: PhotoListCell.reuseID, for: indexPath) as! PhotoListCell
        let photo = viewModel.photos[indexPath.row]
        cell.configure(with: photo, isBookmarked: viewModel.isBookmarked(photo)) {
            self.viewModel.toggleBookmark(for: photo)
        }
        return cell
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let height = scrollView.frame.height
        if offsetY > contentHeight - height * 2 {
            if !footerSpinner.isAnimating { footerSpinner.startAnimating() }
            viewModel.fetchMoreIfNeeded(currentIndex: viewModel.photos.count - 1)
        }
    }
}
