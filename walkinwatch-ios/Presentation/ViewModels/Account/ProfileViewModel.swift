//
//  ProfileViewModel.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2025-10-23.
//

import Foundation

@MainActor
final class ProfileViewModel: ObservableObject {
  struct PendingImage {
    let data: Data
    let mimeType: String
    let fileExtension: String
  }
  
  @Published var name: String
  @Published var email: String
  @Published private(set) var profileImageURL: String?
  @Published private(set) var isSaving = false
  @Published var errorMessage: String?
  @Published var didSave = false
  
  private var pendingImage: PendingImage?
  private let authViewModel: AuthViewModel
  private let userService: UserService
  private let minNameLength = 2
  
  init(
    authViewModel: AuthViewModel? = nil,
    userService: UserService = .shared
  ) {
    self.authViewModel = authViewModel ?? AuthViewModel.shared
    self.userService = userService
    
    let user = self.authViewModel.currentUser
    self.name = user?.name ?? ""
    self.email = user?.email ?? ""
    self.profileImageURL = user?.profileImageURL
  }
  
  var currentUser: UserData? {
    authViewModel.currentUser
  }
  
  var hasChanges: Bool {
    let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
    let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
    let originalName = authViewModel.currentUser?.name ?? ""
    let originalEmail = authViewModel.currentUser?.email ?? ""
    
    return pendingImage != nil ||
    trimmedName != originalName ||
    trimmedEmail.caseInsensitiveCompare(originalEmail) != .orderedSame
  }
  
  func setPendingImage(_ image: PendingImage?) {
    pendingImage = image
  }
  
  func clearPendingImage() {
    pendingImage = nil
  }
  
  func profileImageURLValue() -> URL? {
    guard let profileImageURL = authViewModel.currentUser?.profileImageURL ??
            profileImageURL else {
      return nil
    }
    
    return URL(string: profileImageURL.trimmingCharacters(in: .whitespacesAndNewlines))
  }
  
  func saveChanges() async {
    guard let token = authViewModel.token else {
      errorMessage = "Please sign in to update your profile."
      return
    }
    
    let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
    let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
    
    guard !trimmedName.isEmpty else {
      errorMessage = "Name cannot be empty."
      return
    }
    
    guard trimmedName.count >= minNameLength else {
      errorMessage = "Name must be at least \(minNameLength) characters."
      return
    }
    
    guard isValidEmail(trimmedEmail) else {
      errorMessage = "Please enter a valid email address."
      return
    }
    
    isSaving = true
    errorMessage = nil
    didSave = false
    
    defer { isSaving = false }
    
    let previousEmail = authViewModel.currentUser?.email
    do {
      var latestUser = authViewModel.currentUser
      
      if shouldUpdateProfile(name: trimmedName, email: trimmedEmail, current: latestUser) {
        let updated = try await userService.updateProfile(name: trimmedName, email: trimmedEmail, token: token)
        latestUser = updated
        authViewModel.setCurrentUser(updated)
        profileImageURL = updated.profileImageURL
        ProfileImageCache.shared.transferCache(from: previousEmail, to: updated.email)
      }
      
      if let pending = pendingImage {
        let updated = try await userService.uploadProfileImage(
          imageData: pending.data,
          mimeType: pending.mimeType,
          fileExtension: pending.fileExtension,
          token: token
        )
        latestUser = updated
        authViewModel.setCurrentUser(updated)
        profileImageURL = updated.profileImageURL
        ProfileImageCache.shared.store(imageData: pending.data, for: updated.email)
        pendingImage = nil
      }
      
      if let latestUser {
        name = latestUser.name
        email = latestUser.email
      }
      
      didSave = true
    } catch {
      errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
    }
  }
  
  private func shouldUpdateProfile(name: String, email: String, current: UserData?) -> Bool {
    guard let current else {
      return true
    }
    
    return current.name != name ||
    current.email.caseInsensitiveCompare(email) != .orderedSame
  }
  
  private func isValidEmail(_ email: String) -> Bool {
    let pattern = #"^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$"#
    return email.range(of: pattern, options: [.regularExpression, .caseInsensitive]) != nil
  }
}
