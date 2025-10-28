//
//  PhotoListCell.swift
//  PicsumBrowser
//
//  Created by macbook on 25/10/25.
//

import UIKit

final class PhotoListCell: UITableViewCell {
    static let reuseID = "PhotoListCell"

    private let photoImageView = UIImageView()
    private let authorLabel = UILabel()
    private let bookmarkButton = UIButton(type: .system)
    private let bookmarkSpinner = UIActivityIndicatorView(style: .medium)

    private var onBookmarkTapped: (() -> Void)?
    private var isLoadingBookmark = false
    private var currentTask: URLSessionDataTask?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func prepareForReuse() {
        super.prepareForReuse()
        currentTask?.cancel()
        photoImageView.image = nil
        bookmarkSpinner.stopAnimating()
        bookmarkButton.isHidden = false
        isLoadingBookmark = false
    }

    private func setupUI() {
        photoImageView.contentMode = .scaleAspectFill
        photoImageView.clipsToBounds = true
        photoImageView.layer.cornerRadius = 12
        photoImageView.layer.shadowColor = UIColor.black.cgColor
        photoImageView.layer.shadowOpacity = 0.1
        photoImageView.layer.shadowRadius = 4
        photoImageView.layer.shadowOffset = CGSize(width: 0, height: 2)

        authorLabel.font = .preferredFont(forTextStyle: .headline)
        authorLabel.adjustsFontForContentSizeCategory = true
        authorLabel.numberOfLines = 2

        bookmarkButton.setImage(UIImage(systemName: "bookmark"), for: .normal)
        bookmarkButton.tintColor = .systemBlue
        bookmarkButton.addTarget(self, action: #selector(bookmarkTapped), for: .touchUpInside)

        bookmarkSpinner.hidesWhenStopped = true
        bookmarkSpinner.color = .gray

        let buttonStack = UIStackView(arrangedSubviews: [bookmarkButton, bookmarkSpinner])
        buttonStack.axis = .horizontal
        buttonStack.spacing = 6
        buttonStack.alignment = .center

        let header = UIStackView(arrangedSubviews: [authorLabel, buttonStack])
        header.axis = .horizontal
        header.distribution = .equalSpacing
        header.alignment = .center

        let stack = UIStackView(arrangedSubviews: [photoImageView, header])
        stack.axis = .vertical
        stack.spacing = 8
        contentView.addSubview(stack)

        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            photoImageView.heightAnchor.constraint(equalToConstant: 200)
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
            self.photoImageView.image = cached
            return
        }

        guard let url = URL(string: urlString) else { return }
        currentTask = URLSession.shared.dataTask(with: url) { data, _, _ in
            guard let data = data, let image = UIImage(data: data) else { return }
            ImageCache.shared.setObject(image, forKey: urlString as NSString)
            DispatchQueue.main.async { self.photoImageView.image = image }
        }
        currentTask?.resume()
    }
}
