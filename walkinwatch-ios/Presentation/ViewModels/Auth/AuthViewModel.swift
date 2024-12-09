//
//  AuthViewModel.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-27.
//

import Foundation

class AuthViewModel: ObservableObject {
  static let shared = AuthViewModel()
  
  @Published var email = ""
  @Published var password = ""
  @Published var isLoading = false
  @Published var errorMessage: String?
  @Published var currentUser: UserData?
  @Published var name = ""
  @Published var token: String?
  
  private init() {
    self.currentUser = UserDefaultsManager.shared.getUser()
    self.token = UserDefaultsManager.shared.getToken()
  }
  
  func signIn(isSignUp: Bool, completion: @escaping (Bool) -> Void) {
    isLoading = true
    errorMessage = nil
    
    let baseURL = Config.REST.baseURL + "/users"
    let endpoint = isSignUp ? "/register" : "/login"
    guard let url = URL(string: baseURL + endpoint) else { return }
    
    var body: [String: Any] = [
      "email": email,
      "password": password
    ]
    
    if isSignUp {
      body["name"] = name
    }
    
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.httpBody = try? JSONSerialization.data(withJSONObject: body)
    
    URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
      DispatchQueue.main.async {
        self?.isLoading = false
        
        if let error = error {
          self?.errorMessage = error.localizedDescription
          completion(false)
          return
        }
        
        guard let httpResponse = response as? HTTPURLResponse else {
          self?.errorMessage = "Invalid response"
          completion(false)
          return
        }
        
        guard let data = data else {
          self?.errorMessage = "No data received"
          completion(false)
          return
        }
        
        switch httpResponse.statusCode {
        case 200...299:
          do {
            if isSignUp {
              let response = try JSONDecoder().decode(RegisterResponse.self, from: data)
              self?.currentUser = response.data
              self?.token = nil
              UserDefaultsManager.shared.saveUser(response.data)
              completion(true)
            } else {
              let response = try JSONDecoder().decode(LoginResponse.self, from: data)
              self?.currentUser = response.data.user
              self?.token = response.data.token
              UserDefaultsManager.shared.saveUser(response.data.user)
              if let token = response.data.token {
                UserDefaultsManager.shared.saveToken(token)
              }
              completion(true)
            }
          } catch {
            print("Decode error:", error)
            self?.errorMessage = "Failed to parse success response"
            completion(false)
          }
          
        default:
          do {
            let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
            self?.errorMessage = errorResponse.message
          } catch {
            self?.errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error occurred"
          }
          completion(false)
        }
      }
    }.resume()
  }
  
  func signOut(completion: @escaping () -> Void) {
    isLoading = true
    
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
      self.isLoading = false
      self.currentUser = nil
      self.email = ""
      self.password = ""
      self.name = ""
      self.token = nil
      UserDefaultsManager.shared.clearAll()
      completion()
    }
  }
}
