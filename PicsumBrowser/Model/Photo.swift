//
//  Photo.swift
//  PicsumBrowser
//
//  Created by macbook on 25/10/25.
//

import Foundation

struct Photo: Codable, Equatable, Hashable {
    let id: String
    let author: String
    let download_url: String
}
