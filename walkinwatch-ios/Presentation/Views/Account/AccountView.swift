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
      })
      .task {
        await appointmentsViewModel.forceRefresh()
      }
    }
  }
  
  private var profileSection: some View {
    Section(header: Text("Profile")) {
      HStack {
        AsyncImage(url: URL(string: authViewModel.currentUser?.profileImageURL ?? "")) { image in
          image.resizable()
        } placeholder: {
          Image(systemName: "person.circle.fill")
            .resizable()
            .foregroundColor(.blue)
        }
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
      NavigationLink(destination: Text("Edit Profile")) {
        Label("Edit Profile", systemImage: "person")
      }
      
      NavigationLink(destination: Text("Notifications")) {
        Label("Notifications", systemImage: "bell")
      }
      
      NavigationLink(destination: Text("Privacy")) {
        Label("Privacy", systemImage: "lock")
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
}
