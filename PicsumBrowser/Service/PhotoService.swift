//
//  PhotoService.swift
//  PicsumBrowser
//
//  Created by macbook on 25/10/25.
//

import Foundation

enum PhotoServiceError: Error {
    case invalidURL
    case requestFailed
    case decodingFailed
}

final class PhotoService {
    func fetchPhotos(page: Int, limit: Int = 10, completion: @escaping (Result<[Photo], PhotoServiceError>) -> Void) {
        guard let url = URL(string: "https://picsum.photos/v2/list?page=\(page)&limit=\(limit)") else {
            completion(.failure(.invalidURL))
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            if error != nil {
                completion(.failure(.requestFailed))
                return
            }

            guard let data = data else {
                completion(.failure(.requestFailed))
                return
            }

            do {
                let photos = try JSONDecoder().decode([Photo].self, from: data)
                completion(.success(photos))
            } catch {
                completion(.failure(.decodingFailed))
            }
        }.resume()
    }
}
