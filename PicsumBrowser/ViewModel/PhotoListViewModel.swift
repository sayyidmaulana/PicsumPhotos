//
//  PhotoListViewModel.swift
//  PicsumBrowser
//
//  Created by macbook on 25/10/25.
//

import Foundation

final class PhotoListViewModel {
    private let service = PhotoService()

    private(set) var photos: [Photo] = []
    private(set) var bookmarkedPhotos: [Photo] = []

    private(set) var currentPage = 1
    private var isLoading = false

    var onUpdate: (() -> Void)?
    var onError: ((String) -> Void)?
    var onBookmarkChanged: (() -> Void)?

    private let bookmarksKey = "bookmarks.items"

    init() {
        loadBookmarks()
    }

    func fetchInitialPhotos() {
        currentPage = 1
        photos.removeAll()
        fetchPhotos(page: currentPage)
    }

    func fetchMoreIfNeeded(currentIndex: Int) {
        guard !isLoading, currentIndex >= photos.count - 3 else { return }
        currentPage += 1
        fetchPhotos(page: currentPage)
    }

    private func fetchPhotos(page: Int) {
        isLoading = true
        service.fetchPhotos(page: page) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isLoading = false
                switch result {
                case .success(let newPhotos):
                    self.photos.append(contentsOf: newPhotos)
                    self.onUpdate?()
                case .failure(let error):
                    self.onError?(error.localizedDescription)
                }
            }
        }
    }

    func toggleBookmark(for photo: Photo) {
        if let index = bookmarkedPhotos.firstIndex(where: { $0.id == photo.id }) {
            bookmarkedPhotos.remove(at: index)
        } else {
            bookmarkedPhotos.append(photo)
        }
        saveBookmarks()
        onBookmarkChanged?()
    }

    func isBookmarked(_ photo: Photo) -> Bool {
        bookmarkedPhotos.contains(where: { $0.id == photo.id })
    }

    private func saveBookmarks() {
        guard let encoded = try? JSONEncoder().encode(bookmarkedPhotos) else { return }
        UserDefaults.standard.set(encoded, forKey: bookmarksKey)
    }

    private func loadBookmarks() {
        guard let data = UserDefaults.standard.data(forKey: bookmarksKey),
              let decoded = try? JSONDecoder().decode([Photo].self, from: data) else {
            bookmarkedPhotos = []
            return
        }
        bookmarkedPhotos = decoded
    }
}
