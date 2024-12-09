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
  let user: UserData
}

struct UserData: Codable, Equatable {
  let name: String
  let email: String
  let profileImageURL: String?
  
  static func == (lhs: UserData, rhs: UserData) -> Bool {
    return lhs.name == rhs.name && lhs.email == rhs.email
  }
}

struct RegisterResponse: Codable {
  let status: String
  let data: UserData
} 
