//
//  PhotoGridCell.swift
//  PicsumBrowser
//
//  Created by macbook on 25/10/25.
//

import UIKit

final class PhotoGridCell: UICollectionViewCell {
    static let reuseID = "PhotoGridCell"

    private let imageView = UIImageView()
    private let authorLabel = UILabel()
    private let bookmarkButton = UIButton(type: .system)
    private let bookmarkSpinner = UIActivityIndicatorView(style: .medium)

    private var onBookmarkTapped: (() -> Void)?
    private var isLoadingBookmark = false
    private var currentTask: URLSessionDataTask?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func prepareForReuse() {
        super.prepareForReuse()
        currentTask?.cancel()
        imageView.image = nil
        bookmarkSpinner.stopAnimating()
        bookmarkButton.isHidden = false
        isLoadingBookmark = false
    }

    private func setupUI() {
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 8

        authorLabel.font = .preferredFont(forTextStyle: .headline)
        authorLabel.adjustsFontForContentSizeCategory = true
        authorLabel.textAlignment = .center
        authorLabel.numberOfLines = 2

        bookmarkButton.setImage(UIImage(systemName: "bookmark"), for: .normal)
        bookmarkButton.tintColor = .systemBlue
        bookmarkButton.addTarget(self, action: #selector(bookmarkTapped), for: .touchUpInside)

        bookmarkSpinner.hidesWhenStopped = true
        bookmarkSpinner.color = .gray

        contentView.addSubview(imageView)
        contentView.addSubview(authorLabel)
        contentView.addSubview(bookmarkButton)
        contentView.addSubview(bookmarkSpinner)

        imageView.translatesAutoresizingMaskIntoConstraints = false
        authorLabel.translatesAutoresizingMaskIntoConstraints = false
        bookmarkButton.translatesAutoresizingMaskIntoConstraints = false
        bookmarkSpinner.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            imageView.heightAnchor.constraint(equalTo: imageView.widthAnchor),

            authorLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 4),
            authorLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            authorLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
            authorLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -4),

            bookmarkButton.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            bookmarkButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),

            bookmarkSpinner.centerXAnchor.constraint(equalTo: bookmarkButton.centerXAnchor),
            bookmarkSpinner.centerYAnchor.constraint(equalTo: bookmarkButton.centerYAnchor)
        ])
    }

    @objc private func bookmarkTapped() {
        guard !isLoadingBookmark else { return }
        isLoadingBookmark = true
        bookmarkButton.isHidden = true
        bookmarkSpinner.startAnimating()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.isLoadingBookmark = false
            self.bookmarkSpinner.stopAnimating()
            self.bookmarkButton.isHidden = false
            self.onBookmarkTapped?()
        }
    }

    func configure(with photo: Photo, isBookmarked: Bool, onBookmarkTapped: @escaping () -> Void) {
        authorLabel.text = photo.author
        bookmarkButton.setImage(UIImage(systemName: isBookmarked ? "bookmark.fill" : "bookmark"), for: .normal)
        self.onBookmarkTapped = onBookmarkTapped
        loadImage(from: photo.download_url)
    }

    private func loadImage(from urlString: String) {
        if let cached = ImageCache.shared.object(forKey: urlString as NSString) {
            self.imageView.image = cached
            return
        }
        guard let url = URL(string: urlString) else { return }
        currentTask = URLSession.shared.dataTask(with: url) { data, _, _ in
            guard let data = data, let image = UIImage(data: data) else { return }
            ImageCache.shared.setObject(image, forKey: urlString as NSString)
            DispatchQueue.main.async { self.imageView.image = image }
        }
        currentTask?.resume()
    }
}
