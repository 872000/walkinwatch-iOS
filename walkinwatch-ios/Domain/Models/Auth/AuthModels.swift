//
//  AuthModels.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-27.
//

import Foundation

struct LoginResponse: Codable {
  let status: String
  let data: LoginData
}

struct LoginData: Codable {
  let token: String?
  let accessToken: String?
  let user: UserData
}

struct UserData: Codable, Equatable {
  let name: String
  let email: String
  let profileImageURL: String?
  
  private enum CodingKeys: String, CodingKey {
    case name
    case email
    case profileImageURL = "profileImageUrl"
  }
  
  static func == (lhs: UserData, rhs: UserData) -> Bool {
    return lhs.name == rhs.name &&
    lhs.email == rhs.email &&
    lhs.profileImageURL == rhs.profileImageURL
  }
}

extension UserData {
  func resolvingProfileImageURL(resourceBaseURL: String) -> UserData {
    guard
      let profileImageURL,
      !profileImageURL.isEmpty
    else {
      return self
    }
    
    if profileImageURL.lowercased().hasPrefix("http://") ||
        profileImageURL.lowercased().hasPrefix("https://") ||
        profileImageURL.lowercased().hasPrefix("gs://") ||
        profileImageURL.lowercased().hasPrefix("gcs://") {
      return self
    }
    
    guard let baseURL = URL(string: resourceBaseURL),
          let resolvedURL = URL(string: profileImageURL, relativeTo: baseURL)?.absoluteString else {
      return self
    }
    
    return UserData(name: name, email: email, profileImageURL: resolvedURL)
  }
}
