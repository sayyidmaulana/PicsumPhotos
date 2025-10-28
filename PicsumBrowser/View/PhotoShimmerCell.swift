//
//  PhotoShimmerCell.swift
//  PicsumBrowser
//
//  Created by macbook on 25/10/25.
//

import UIKit

final class PhotoShimmerCell: UICollectionViewCell {
    static let reuseID = "PhotoShimmerCell"

    private let shimmerImage = ShimmerView()
    private let shimmerText = ShimmerView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func setupUI() {
        shimmerImage.layer.cornerRadius = 10
        shimmerText.layer.cornerRadius = 4

        contentView.addSubview(shimmerImage)
        contentView.addSubview(shimmerText)

        shimmerImage.translatesAutoresizingMaskIntoConstraints = false
        shimmerText.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            shimmerImage.topAnchor.constraint(equalTo: contentView.topAnchor),
            shimmerImage.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            shimmerImage.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            shimmerImage.heightAnchor.constraint(equalTo: shimmerImage.widthAnchor),

            shimmerText.topAnchor.constraint(equalTo: shimmerImage.bottomAnchor, constant: 8),
            shimmerText.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            shimmerText.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            shimmerText.heightAnchor.constraint(equalToConstant: 12),
            shimmerText.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8)
        ])
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        shimmerImage.stopShimmering()
        shimmerText.stopShimmering()
    }

    func startLoading() {
        shimmerImage.startShimmering()
        shimmerText.startShimmering()
    }
}
