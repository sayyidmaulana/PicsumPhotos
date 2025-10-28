//
//  ImageCache.swift
//  PicsumBrowser
//
//  Created by macbook on 25/10/25.
//

import UIKit

final class ImageCache {
    static let shared = NSCache<NSString, UIImage>()
}
