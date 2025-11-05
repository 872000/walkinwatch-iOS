//
//  AuthViewModel.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-27.
//

import Foundation

@MainActor
class AuthViewModel: ObservableObject {
  static let shared = AuthViewModel()
  
  @Published var email = ""
  @Published var password = ""
  @Published var isLoading = false
  @Published var errorMessage: String?
  @Published var currentUser: UserData?
  @Published var name = ""
  @Published var token: String?

  private let userService = UserService.shared
  private var refreshTask: Task<LoginData, Error>?
  
  private init() {
    let storedUser = UserDefaultsManager.shared.getUser()
    self.currentUser = storedUser?.resolvingProfileImageURL(resourceBaseURL: Config.REST.resourceBaseURL)
    self.token = UserDefaultsManager.shared.getToken()
  }

  private func applySession(from loginData: LoginData) {
    let resolvedUser = loginData.user.resolvingProfileImageURL(resourceBaseURL: Config.REST.resourceBaseURL)
    setCurrentUser(resolvedUser)
    let accessToken = loginData.accessToken ?? loginData.token
    token = accessToken
    if let token = accessToken {
      UserDefaultsManager.shared.saveToken(token)
    }
    errorMessage = nil
  }

  private func handleExpiredSession() {
    token = nil
    currentUser = nil
    errorMessage = "Your session expired. Please sign in again."
    UserDefaultsManager.shared.clearAll()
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
      Task { @MainActor in
        guard let self else { return }
        self.isLoading = false
        
        if let error = error {
          self.errorMessage = error.localizedDescription
          completion(false)
          return
        }
        
        guard let httpResponse = response as? HTTPURLResponse else {
          self.errorMessage = "Invalid response"
          completion(false)
          return
        }
        
        guard let data = data else {
          self.errorMessage = "No data received"
          completion(false)
          return
        }
        
        switch httpResponse.statusCode {
        case 200...299:
          do {
            let response = try JSONDecoder().decode(LoginResponse.self, from: data)
            self.applySession(from: response.data)
            completion(true)
          } catch {
            print("Decode error:", error)
            self.errorMessage = "Failed to parse success response"
            completion(false)
          }
          
        default:
          do {
            let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
            self.errorMessage = errorResponse.message
          } catch {
            self.errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error occurred"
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

  func setCurrentUser(_ user: UserData) {
    currentUser = user
    UserDefaultsManager.shared.saveUser(user)
  }
  
  func refreshSession() async -> Bool {
    if let refreshTask {
      do {
        let loginData = try await refreshTask.value
        applySession(from: loginData)
        return true
      } catch {
        return false
      }
    }

    let service = userService
    let task = Task<LoginData, Error> {
      try await service.refreshSession()
    }
    refreshTask = task
    defer { refreshTask = nil }

    do {
      let loginData = try await task.value
      self.applySession(from: loginData)
      return true
    } catch {
      self.handleExpiredSession()
      return false
    }
  }
  
  func refreshProfile() async {
    guard let token = token else { return }
    do {
      let user = try await userService.fetchCurrentUser(token: token)
      setCurrentUser(user)
    } catch {
      // Silently ignore refresh failures to avoid disrupting the session UI
    }
  }
}
