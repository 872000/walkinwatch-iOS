//
//  UserDefaultsManager.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import Foundation
import KeychainSwift

class UserDefaultsManager {
  static let shared = UserDefaultsManager()
  private let defaults = UserDefaults.standard
  private let keychain = KeychainSwift()
  
  private enum Keys {
    static let currentUser = "currentUser"
    static let authToken = "authToken"
  }
  
  private init() {}
  
  func saveUser(_ user: UserData) {
    if let encoded = try? JSONEncoder().encode(user) {
      defaults.set(encoded, forKey: Keys.currentUser)
    }
  }
  
  func getUser() -> UserData? {
    guard let userData = defaults.data(forKey: Keys.currentUser),
          let user = try? JSONDecoder().decode(UserData.self, from: userData) else {
      return nil
    }
    return user
  }
  
  func saveToken(_ token: String) {
    keychain.set(token, forKey: Keys.authToken)
  }
  
  func getToken() -> String? {
    return keychain.get(Keys.authToken)
  }
  
  func clearAll() {
    defaults.removeObject(forKey: Keys.currentUser)
    keychain.delete(Keys.authToken)
  }
} 
