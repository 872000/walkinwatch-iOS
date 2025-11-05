//
//  ProfileImageLoader.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2025-10-23.
//

import Foundation
import UIKit

@MainActor
final class ProfileImageLoader: ObservableObject {
  @Published private(set) var image: UIImage?
  @Published private(set) var isLoading = false

  private var userIdentifier: String?
  private var currentURLString: String?
  private var dataTask: URLSessionDataTask?

  private let cache: ProfileImageCache

  init(
    userEmail: String?,
    imageURL: URL?,
    cache: ProfileImageCache = .shared
  ) {
    self.cache = cache
    self.userIdentifier = ProfileImageLoader.cacheIdentifier(from: userEmail)
    if let cached = cache.synchronousImage(for: self.userIdentifier) {
      self.image = cached
    }
    loadCachedImage()
    update(userEmail: userEmail, imageURL: imageURL)
  }

  func update(userEmail: String?, imageURL: URL?) {
    let identifier = ProfileImageLoader.cacheIdentifier(from: userEmail)

    if identifier != userIdentifier {
      userIdentifier = identifier
    }

    guard let imageURL else {
      currentURLString = nil
      cache.removeCachedImage(for: userIdentifier)
      image = nil
      return
    }

    loadCachedImage()

    guard imageURL.absoluteString != currentURLString else {
      return
    }

    currentURLString = imageURL.absoluteString
    fetchRemoteImage(from: imageURL)
  }

  private func loadCachedImage() {
    guard let userIdentifier else {
      image = nil
      return
    }

    cache.cachedImage(for: userIdentifier) { [weak self] cached in
      guard let self else { return }
      if let cached {
        self.image = cached
      }
    }
  }

  private func fetchRemoteImage(from url: URL) {
    dataTask?.cancel()

    var request = URLRequest(url: url)
    request.cachePolicy = .reloadIgnoringLocalCacheData

    isLoading = true

    dataTask = URLSession.shared.dataTask(with: request) { [weak self] data, _, _ in
      guard let self else { return }
      Task { @MainActor in
        self.isLoading = false
        guard let data,
              let image = UIImage(data: data) else {
          return
        }
        self.image = image
        self.cache.store(imageData: data, for: self.userIdentifier)
      }
    }
    dataTask?.resume()
  }

  deinit {
    dataTask?.cancel()
  }

  private static func cacheIdentifier(from email: String?) -> String? {
    guard let email = email?.trimmingCharacters(in: .whitespacesAndNewlines),
          !email.isEmpty else {
      return nil
    }
    return email.lowercased()
  }
}
