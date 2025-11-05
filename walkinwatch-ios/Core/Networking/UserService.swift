//
//  UserService.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2025-10-23.
//

import Foundation

enum UserServiceError: LocalizedError {
  case invalidURL
  case invalidResponse
  case unauthorized
  case serverError(String)
  case networkError(Error)
  case uploadFailed
  
  var errorDescription: String? {
    switch self {
    case .invalidURL:
      return "Couldn't build the request URL."
    case .invalidResponse:
      return "The server returned an unexpected response."
    case .unauthorized:
      return "You need to sign in again to continue."
    case .serverError(let message):
      return message
    case .networkError(let error):
      return error.localizedDescription
    case .uploadFailed:
      return "We couldn't upload your profile picture. Please try again."
    }
  }
}

final class UserService {
  static let shared = UserService()
  
  private let session: URLSession
  private let apiBaseURL: String
  private let resourceBaseURL: String
  
  init(
    session: URLSession = .shared,
    apiBaseURL: String = Config.REST.baseURL,
    resourceBaseURL: String = Config.REST.resourceBaseURL
  ) {
    self.session = session
    self.apiBaseURL = apiBaseURL
    self.resourceBaseURL = resourceBaseURL
  }
  
  func fetchCurrentUser(token: String) async throws -> UserData {
    guard let url = URL(string: apiBaseURL + "/users/me") else {
      throw UserServiceError.invalidURL
    }
    
    var request = URLRequest(url: url)
    request.httpMethod = "GET"
    request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
    
    let (data, response) = try await session.data(for: request)
    return try handleUserResponse(data: data, response: response)
  }

  func refreshSession() async throws -> LoginData {
    guard let url = URL(string: apiBaseURL + "/users/refresh") else {
      throw UserServiceError.invalidURL
    }

    var request = URLRequest(url: url)
    request.httpMethod = "POST"

    let (data, response): (Data, URLResponse)

    do {
      (data, response) = try await session.data(for: request)
    } catch {
      throw UserServiceError.networkError(error)
    }

    guard let httpResponse = response as? HTTPURLResponse else {
      throw UserServiceError.invalidResponse
    }

    let decoder = JSONDecoder()

    switch httpResponse.statusCode {
    case 200...299:
      let apiResponse = try decoder.decode(LoginResponse.self, from: data)
      return apiResponse.data

    case 401:
      throw UserServiceError.unauthorized

    default:
      if let errorResponse = try? decoder.decode(ErrorResponse.self, from: data) {
        throw UserServiceError.serverError(errorResponse.message)
      }
      throw UserServiceError.serverError(String(data: data, encoding: .utf8) ?? "Unknown error")
    }
  }
  
  func updateProfile(name: String, email: String, token: String) async throws -> UserData {
    guard let url = URL(string: apiBaseURL + "/users/me") else {
      throw UserServiceError.invalidURL
    }
    
    var request = URLRequest(url: url)
    request.httpMethod = "PUT"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
    
    let body = ["name": name, "email": email]
    request.httpBody = try JSONSerialization.data(withJSONObject: body, options: [])
    
    let (data, response) = try await session.data(for: request)
    return try handleUserResponse(data: data, response: response)
  }
  
  func uploadProfileImage(
    imageData: Data,
    mimeType: String,
    fileExtension: String,
    token: String
  ) async throws -> UserData {
    guard let url = URL(string: apiBaseURL + "/users/me/profile-picture") else {
      throw UserServiceError.invalidURL
    }
    
    let boundary = "Boundary-\(UUID().uuidString)"
    
    var request = URLRequest(url: url)
    request.httpMethod = "PUT"
    request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
    request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
    
    var body = Data()
    let lineBreak = "\r\n"
    
    body.append("--\(boundary)\(lineBreak)")
    body.append("Content-Disposition: form-data; name=\"profileImage\"; filename=\"profile.\(fileExtension)\"\(lineBreak)")
    body.append("Content-Type: \(mimeType)\(lineBreak)\(lineBreak)")
    body.append(imageData)
    body.append(lineBreak)
    body.append("--\(boundary)--\(lineBreak)")
    
    request.httpBody = body
    
    let (data, response) = try await session.data(for: request)
    return try handleUserResponse(data: data, response: response)
  }
  
  private func handleUserResponse(data: Data, response: URLResponse) throws -> UserData {
    guard let httpResponse = response as? HTTPURLResponse else {
      throw UserServiceError.invalidResponse
    }
    
    let decoder = JSONDecoder()
    
    switch httpResponse.statusCode {
    case 200...299:
      let apiResponse = try decoder.decode(APIResponse<UserData>.self, from: data)
      return apiResponse.data.resolvingProfileImageURL(resourceBaseURL: resourceBaseURL)
      
    case 401:
      throw UserServiceError.unauthorized
      
    default:
      if let errorResponse = try? decoder.decode(ErrorResponse.self, from: data) {
        throw UserServiceError.serverError(errorResponse.message)
      }
      throw UserServiceError.serverError(String(data: data, encoding: .utf8) ?? "Unknown error")
    }
  }
}

private extension Data {
  mutating func append(_ string: String) {
    if let data = string.data(using: .utf8) {
      append(data)
    }
  }
}
