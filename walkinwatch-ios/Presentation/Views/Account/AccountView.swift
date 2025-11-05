//
//  AccountView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-27.
//

import SwiftUI

struct AccountView: View {
  @EnvironmentObject var authViewModel: AuthViewModel
  @Environment(\.presentationMode) var presentationMode
  @Binding var isAuthenticated: Bool
  @StateObject private var appointmentsViewModel = AppointmentsViewModel()
  @StateObject private var profileImageLoader = ProfileImageLoader(
    userEmail: AuthViewModel.shared.currentUser?.email,
    imageURL: AccountView.initialProfileImageURL()
  )
  private let primaryColor = Color.teal
  
  var body: some View {
    NavigationView {
      List {
        profileSection
        appointmentsSection
        settingsSection
        signOutSection
      }
      .navigationTitle("Account")
      .navigationBarItems(trailing: Button("Done") {
        presentationMode.wrappedValue.dismiss()
      }
      .foregroundColor(primaryColor))
      .task {
        async let appointmentsTask: Void = appointmentsViewModel.forceRefresh()
        async let profileTask: Void = authViewModel.refreshProfile()
        _ = await (appointmentsTask, profileTask)
      }
    }
    .tint(primaryColor)
    .onAppear {
      profileImageLoader.update(
        userEmail: authViewModel.currentUser?.email,
        imageURL: resolvedProfileImageURL()
      )
    }
    .onChange(of: authViewModel.currentUser, initial: false) { _, newValue in
      profileImageLoader.update(
        userEmail: newValue?.email,
        imageURL: resolvedProfileImageURL(for: newValue)
      )
    }
  }
  
  private var profileSection: some View {
    Section(header: Text("Profile")) {
      HStack {
        profileImageView
          .frame(width: 60, height: 60)
        
        VStack(alignment: .leading) {
          Text(authViewModel.currentUser?.name ?? "")
            .font(.headline)
          Text(authViewModel.currentUser?.email ?? "")
            .font(.subheadline)
            .foregroundColor(.gray)
        }
      }
      .padding(.vertical, 8)
    }
  }
  
  private var appointmentsSection: some View {
    Section(header: Text("Appointments")) {
      NavigationLink(destination: AppointmentsListView().environmentObject(appointmentsViewModel)) {
        HStack {
          Label("My Appointments", systemImage: "calendar")
            .foregroundColor(primaryColor)
          Spacer()
          if let count = appointmentsViewModel.appointments?.count {
            Text("\(count)")
              .foregroundColor(.secondary)
              .font(.subheadline)
          }
        }
      }
    }
  }
  
  private var settingsSection: some View {
    Section {
      NavigationLink(destination: EditProfileView()) {
        Label("Edit Profile", systemImage: "person")
          .foregroundColor(primaryColor)
      }
      
      NavigationLink(destination: Text("Notifications")) {
        Label("Notifications", systemImage: "bell")
          .foregroundColor(primaryColor)
      }
      
      NavigationLink(destination: Text("Privacy")) {
        Label("Privacy", systemImage: "lock")
          .foregroundColor(primaryColor)
      }
    }
  }
  
  private var signOutSection: some View {
    Section {
      Button(action: {
        authViewModel.signOut { [self] in
          isAuthenticated = false
          presentationMode.wrappedValue.dismiss()
        }
      }) {
        if authViewModel.isLoading {
          HStack {
            ProgressView()
            Text("Signing out...")
              .foregroundColor(.red)
          }
        } else {
          Label("Sign Out", systemImage: "arrow.right.square")
            .foregroundColor(.red)
        }
      }
      .disabled(authViewModel.isLoading)
    }
  }
  
  private var profileImageView: some View {
    Group {
      if let image = profileImageLoader.image {
        Image(uiImage: image)
          .resizable()
          .scaledToFill()
          .clipShape(Circle())
      } else if profileImageLoader.isLoading && resolvedProfileImageURL() != nil {
        ProgressView()
          .frame(maxWidth: .infinity, maxHeight: .infinity)
      } else {
        placeholderAvatar
      }
    }
  }
  
  private var placeholderAvatar: some View {
    Image(systemName: "person.circle.fill")
      .resizable()
      .scaledToFit()
      .foregroundColor(primaryColor.opacity(0.6))
      .clipShape(Circle())
  }
  
  private func resolvedProfileImageURL() -> URL? {
    resolvedProfileImageURL(for: authViewModel.currentUser)
  }

  private func resolvedProfileImageURL(for user: UserData?) -> URL? {
    guard
      let urlString = user?.profileImageURL?.trimmingCharacters(in: .whitespacesAndNewlines),
      !urlString.isEmpty
    else {
      return nil
    }

    if let url = URL(string: urlString) {
      return url
    }

    let encoded = urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)
    return encoded.flatMap(URL.init(string:))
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
