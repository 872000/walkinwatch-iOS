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
  
  var body: some View {
    NavigationView {
      List {
        Section(header: Text("Profile")) {
          HStack {
            Image(systemName: "person.circle.fill")
              .resizable()
              .frame(width: 60, height: 60)
              .foregroundColor(.blue)
            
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
      .navigationTitle("Account")
      .navigationBarItems(trailing: Button("Done") {
        presentationMode.wrappedValue.dismiss()
      })
    }
  }
}
