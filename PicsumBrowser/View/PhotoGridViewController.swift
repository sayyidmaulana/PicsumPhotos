//
//  PhotoListViewController+Extension.swift
//  PicsumBrowser
//
//  Created by macbook on 25/10/25.
//

import UIKit

final class PhotoGridViewController: UIViewController {
    private let viewModel: PhotoListViewModel
    private var collectionView: UICollectionView!
    private let spinner = UIActivityIndicatorView(style: .large)
    private let footerSpinner = UIActivityIndicatorView(style: .medium)
    private let refreshControl = UIRefreshControl()

    init(viewModel: PhotoListViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
        title = "Grid"
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupCollectionView()
        setupSpinners()
        setupBindings()
        viewModel.fetchInitialPhotos()
    }

    private func setupCollectionView() {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 8
        layout.minimumInteritemSpacing = 8
        
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .systemBackground
        collectionView.register(PhotoGridCell.self, forCellWithReuseIdentifier: PhotoGridCell.reuseID)
        collectionView.register(PhotoShimmerCell.self, forCellWithReuseIdentifier: PhotoShimmerCell.reuseID)
        collectionView.dataSource = self
        collectionView.delegate = self

        refreshControl.addTarget(self, action: #selector(refreshPulled), for: .valueChanged)
        collectionView.refreshControl = refreshControl

        view.addSubview(collectionView)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 8),
            collectionView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -8),
            collectionView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }

    @objc private func refreshPulled() {
        viewModel.fetchInitialPhotos()
    }

    private func setupSpinners() {
        spinner.hidesWhenStopped = true
        footerSpinner.hidesWhenStopped = true
        footerSpinner.color = .gray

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
            self.collectionView.reloadData()
        }

        viewModel.onError = { [weak self] msg in
            guard let self else { return }
            self.spinner.stopAnimating()
            self.footerSpinner.stopAnimating()
            self.refreshControl.endRefreshing()
            let alert = UIAlertController(title: "Error", message: msg, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            self.present(alert, animated: true)
        }

        viewModel.onBookmarkChanged = { [weak self] in
            self?.collectionView.reloadData()
        }
    }
}

extension PhotoGridViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ cv: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return viewModel.photos.isEmpty ? 8 : viewModel.photos.count
    }

    func collectionView(_ cv: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if viewModel.photos.isEmpty {
            let cell = cv.dequeueReusableCell(withReuseIdentifier: PhotoShimmerCell.reuseID, for: indexPath) as! PhotoShimmerCell
            cell.startLoading()
            return cell
        }

        let cell = cv.dequeueReusableCell(withReuseIdentifier: PhotoGridCell.reuseID, for: indexPath) as! PhotoGridCell
        let photo = viewModel.photos[indexPath.row]
        cell.configure(with: photo, isBookmarked: viewModel.isBookmarked(photo)) {
            self.viewModel.toggleBookmark(for: photo)
        }
        return cell
    }

    func collectionView(_ cv: UICollectionView, layout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let totalSpacing: CGFloat = 8 * 3
        let width = (cv.bounds.width - totalSpacing) / 2
        return CGSize(width: width, height: width + 40)
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let height = scrollView.frame.height

        if offsetY > contentHeight - height * 2 {
            if !footerSpinner.isAnimating {
                footerSpinner.center = CGPoint(x: collectionView.bounds.midX, y: contentHeight + 25)
                footerSpinner.startAnimating()
                collectionView.addSubview(footerSpinner)
            }
            viewModel.fetchMoreIfNeeded(currentIndex: viewModel.photos.count - 1)
        }
    }
}
