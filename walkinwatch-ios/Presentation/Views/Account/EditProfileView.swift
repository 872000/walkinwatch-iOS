//
//  EditProfileView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2025-10-23.
//

import PhotosUI
import SwiftUI
import UniformTypeIdentifiers
import UIKit

struct EditProfileView: View {
  @Environment(\.dismiss) private var dismiss
  @StateObject private var viewModel = ProfileViewModel()
  @StateObject private var profileImageLoader = ProfileImageLoader(
    userEmail: AuthViewModel.shared.currentUser?.email,
    imageURL: EditProfileView.initialProfileImageURL()
  )
  @State private var selectedPhoto: PhotosPickerItem?
  @State private var previewImage: Image?
  @State private var toast: Toast?
  
  private let primaryColor = Color.teal
  
  var body: some View {
    Form {
      Section("Profile Picture") {
        VStack(spacing: 12) {
          ZStack {
            Circle()
              .fill(primaryColor.opacity(0.1))
              .frame(width: 120, height: 120)
            
            if let previewImage {
              previewImage
                .resizable()
                .scaledToFill()
                .frame(width: 120, height: 120)
                .clipShape(Circle())
            } else if let cached = profileImageLoader.image {
              Image(uiImage: cached)
                .resizable()
                .scaledToFill()
                .frame(width: 120, height: 120)
                .clipShape(Circle())
            } else if profileImageLoader.isLoading && viewModel.profileImageURLValue() != nil {
              ProgressView()
            } else {
              defaultAvatar
            }
          }
          
          PhotosPicker(selection: $selectedPhoto, matching: .images) {
            Text("Choose Photo")
              .font(.callout)
              .foregroundColor(primaryColor)
          }
          
          if viewModel.hasChanges, previewImage != nil {
            Button("Remove Selected Photo") {
              previewImage = nil
              selectedPhoto = nil
              viewModel.clearPendingImage()
            }
            .font(.caption)
            .foregroundColor(.red)
          }
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(.vertical, 8)
      }
      
      Section("Details") {
        TextField("Full Name", text: $viewModel.name)
          .textInputAutocapitalization(.words)
          .disableAutocorrection(true)
        
        TextField("Email", text: $viewModel.email)
          .keyboardType(.emailAddress)
          .textInputAutocapitalization(.never)
      }
      
      if let error = viewModel.errorMessage {
        Section {
          Text(error)
            .foregroundColor(.red)
            .font(.footnote)
        }
      }
    }
    .navigationTitle("Edit Profile")
    .navigationBarTitleDisplayMode(.inline)
    .toolbar {
      ToolbarItem(placement: .navigationBarTrailing) {
        Button("Save") {
          Task {
            await viewModel.saveChanges()
            if viewModel.didSave {
              withAnimation {
                toast = Toast(message: "Profile updated", type: .success)
              }
              DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                dismiss()
              }
            }
          }
        }
        .disabled(!viewModel.hasChanges || viewModel.isSaving)
      }
    }
    .overlay(alignment: .top) {
      if let toast {
        ToastView(toast: toast) {
          withAnimation {
            self.toast = nil
          }
        }
        .transition(.move(edge: .top).combined(with: .opacity))
      }
    }
    .overlay {
      if viewModel.isSaving {
        ProgressView("Saving...")
          .progressViewStyle(CircularProgressViewStyle(tint: primaryColor))
          .frame(maxWidth: .infinity, maxHeight: .infinity)
          .background(Color.black.opacity(0.1))
      }
    }
    .onChange(of: selectedPhoto, initial: false) { _, newItem in
      guard let newItem else {
        previewImage = nil
        viewModel.clearPendingImage()
        return
      }
      Task {
        await loadImage(from: newItem)
      }
    }
    .onAppear {
      profileImageLoader.update(
        userEmail: viewModel.currentUser?.email,
        imageURL: viewModel.profileImageURLValue()
      )
    }
    .onChange(of: viewModel.profileImageURL, initial: false) { _, _ in
      profileImageLoader.update(
        userEmail: viewModel.currentUser?.email,
        imageURL: viewModel.profileImageURLValue()
      )
    }
  }
  
  private var defaultAvatar: some View {
    Image(systemName: "person.circle.fill")
      .resizable()
      .scaledToFit()
      .frame(width: 100, height: 100)
      .foregroundColor(primaryColor.opacity(0.6))
  }
  
  private func loadImage(from item: PhotosPickerItem) async {
    guard let data = try? await item.loadTransferable(type: Data.self),
          let uiImage = UIImage(data: data) else {
      viewModel.setPendingImage(nil)
      return
    }
    
    let format = determineFormat(from: item, fallbackData: data)
    viewModel.setPendingImage(ProfileViewModel.PendingImage(
      data: data,
      mimeType: format.mimeType,
      fileExtension: format.fileExtension
    ))
    
    await MainActor.run {
      previewImage = Image(uiImage: uiImage)
    }
  }
  
  private func determineFormat(from item: PhotosPickerItem, fallbackData: Data) -> (mimeType: String, fileExtension: String) {
    if let identifier = item.supportedContentTypes.first?.identifier {
      switch identifier {
      case UTType.jpeg.identifier:
        return ("image/jpeg", "jpg")
      case UTType.heic.identifier:
        return ("image/heic", "heic")
      case UTType.heif.identifier:
        return ("image/heif", "heif")
      case UTType.png.identifier:
        return ("image/png", "png")
      case UTType.webP.identifier:
        return ("image/webp", "webp")
      default:
        break
      }
    }
    
    // Simple heuristic: check leading bytes for PNG or JPEG, fallback to JPEG
    if fallbackData.starts(with: [0x89, 0x50, 0x4E, 0x47]) {
      return ("image/png", "png")
    }
    return ("image/jpeg", "jpg")
  }

  private static func initialProfileImageURL() -> URL? {
    guard let urlString = AuthViewModel.shared.currentUser?.profileImageURL?
      .trimmingCharacters(in: .whitespacesAndNewlines),
          !urlString.isEmpty else {
      return nil
    }

    if let url = URL(string: urlString) {
      return url
    }

    let encoded = urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)
    return encoded.flatMap(URL.init(string:))
  }
}

#Preview {
  NavigationView {
    EditProfileView()
  }
  .environmentObject(AuthViewModel.shared)
}
