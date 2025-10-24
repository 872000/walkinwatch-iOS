//
//  ProfileImageCache.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2025-10-23.
//

import CryptoKit
import Foundation
import UIKit

final class ProfileImageCache {
  static let shared = ProfileImageCache()

  private let cache = NSCache<NSString, UIImage>()
  private let ioQueue = DispatchQueue(label: "com.walkinwatch.profile-image-cache.io", qos: .utility)
  private let directoryURL: URL

  private init() {
    let cachesDirectory = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
    let directory = cachesDirectory?.appendingPathComponent("ProfileImageCache", isDirectory: true)
    self.directoryURL = directory ?? URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)

    ioQueue.async { [directoryURL] in
      do {
        try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
      } catch {
        // Fail silently; the cache will fall back to memory-only mode
      }
    }
  }

  func cachedImage(for identifier: String?, completion: @escaping (UIImage?) -> Void) {
    guard let identifier else {
      completion(nil)
      return
    }

    let cacheKey = identifier as NSString
    if let inMemory = cache.object(forKey: cacheKey) {
      completion(inMemory)
      return
    }

    ioQueue.async { [weak self] in
      guard let self else { return }
      let fileURL = self.fileURL(for: identifier)
      guard let data = try? Data(contentsOf: fileURL),
            let image = UIImage(data: data) else {
        DispatchQueue.main.async { completion(nil) }
        return
      }
      self.cache.setObject(image, forKey: cacheKey)
      DispatchQueue.main.async { completion(image) }
    }
  }

  func store(imageData: Data, for identifier: String?) {
    guard let identifier,
          let image = UIImage(data: imageData) else {
      return
    }
    let cacheKey = identifier as NSString
    cache.setObject(image, forKey: cacheKey)

    ioQueue.async { [weak self] in
      guard let self else { return }
      let fileURL = self.fileURL(for: identifier)
      do {
        try imageData.write(to: fileURL, options: .atomic)
      } catch {
        // Ignore disk write failures; the in-memory cache is still valid
      }
    }
  }

  func store(image: UIImage, for identifier: String?) {
    guard let identifier,
          let data = image.pngData() ?? image.jpegData(compressionQuality: 0.95) else {
      return
    }
    store(imageData: data, for: identifier)
  }

  func removeCachedImage(for identifier: String?) {
    guard let identifier else { return }
    cache.removeObject(forKey: identifier as NSString)
    ioQueue.async { [weak self] in
      guard let self else { return }
      let fileURL = self.fileURL(for: identifier)
      try? FileManager.default.removeItem(at: fileURL)
    }
  }

  func transferCache(from oldIdentifier: String?, to newIdentifier: String?) {
    let oldKey = oldIdentifier?.lowercased()
    let newKey = newIdentifier?.lowercased()

    guard let oldKey, let newKey, oldKey != newKey else {
      return
    }

    cachedImage(for: oldKey) { [weak self] image in
      guard let self, let image else { return }
      self.store(image: image, for: newKey)
      self.removeCachedImage(for: oldKey)
    }
  }

  private func fileURL(for identifier: String) -> URL {
    let digest = SHA256.hash(data: Data(identifier.lowercased().utf8))
    let filename = digest.compactMap { String(format: "%02x", $0) }.joined()
    return directoryURL.appendingPathComponent(filename).appendingPathExtension("cache")
  }

  func synchronousImage(for identifier: String?) -> UIImage? {
    guard let identifier else { return nil }
    let cacheKey = identifier as NSString

    if let inMemory = cache.object(forKey: cacheKey) {
      return inMemory
    }

    let fileURL = fileURL(for: identifier)
    guard let data = try? Data(contentsOf: fileURL),
          let image = UIImage(data: data) else {
      return nil
    }

    cache.setObject(image, forKey: cacheKey)
    return image
  }
}
