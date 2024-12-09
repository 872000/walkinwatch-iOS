//
//  AuthView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-27.
//

import SwiftUI

struct AuthView: View {
  @EnvironmentObject var viewModel: AuthViewModel
  @Binding var isAuthenticated: Bool
  var dismiss: () -> Void
  @State private var isSignUp = false
  
  private let primaryColor = Color.teal
  private let backgroundColor = Color(.systemBackground)
  
  var body: some View {
    NavigationView {
      ZStack {
        backgroundColor
          .overlay(
            Image(systemName: "heart.fill")
              .foregroundStyle(.teal.opacity(0.03))
              .font(.system(size: 200))
          )
          .ignoresSafeArea()
        
        ScrollView {
          VStack(spacing: 30) {
            Image("logo")
              .resizable()
              .scaledToFit()
              .frame(width: 200, height: 200)
              .padding(.top, 40)
            
            VStack(spacing: 8) {
              Text("WalkInWatch")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(primaryColor)
              
              Text(isSignUp ? "Skip the wait at walk-in clinics" : "Find the shortest wait times")
                .font(.subheadline)
                .foregroundColor(.secondary)
            }
            
            VStack(spacing: 16) {
              if isSignUp {
                CustomTextField(text: $viewModel.name,
                                icon: "person.fill",
                                placeholder: "Full Name")
              }
              
              CustomTextField(text: $viewModel.email,
                              icon: "envelope.fill",
                              placeholder: "Email")
              .textInputAutocapitalization(.never)
              .keyboardType(.emailAddress)
              
              CustomSecureField(text: $viewModel.password,
                                icon: "lock.fill",
                                placeholder: "Password")
            }
            .padding(.horizontal)
            
            if let error = viewModel.errorMessage {
              Text(error)
                .foregroundColor(.red)
                .font(.caption)
                .padding(.horizontal)
            }
            
            Button(action: {
              withAnimation {
                viewModel.signIn(isSignUp: isSignUp) { success in
                  if success {
                    isAuthenticated = true
                    dismiss()
                  }
                }
              }
            }) {
              HStack {
                if viewModel.isLoading {
                  ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                  Image(systemName: isSignUp ? "person.badge.plus" : "arrow.right.circle")
                  Text(isSignUp ? "Create Account" : "Sign In")
                    .fontWeight(.semibold)
                }
              }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(primaryColor)
            .foregroundColor(.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .padding(.horizontal)
            .shadow(color: primaryColor.opacity(0.3), radius: 8, x: 0, y: 4)
            .disabled(viewModel.isLoading)
            
            Button(action: {
              withAnimation(.easeInOut) {
                isSignUp.toggle()
              }
            }) {
              Text(isSignUp ? "Already have an account? Sign In" : "New to WalkInWatch? Sign Up")
                .foregroundColor(primaryColor)
                .fontWeight(.medium)
            }
            
            Text("Real-time wait times to help you make informed decisions")
              .font(.caption2)
              .foregroundColor(.secondary)
              .padding(.top)
          }
          .padding()
        }
      }
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .navigationBarTrailing) {
          Button("Cancel") {
            dismiss()
          }
          .foregroundColor(primaryColor)
        }
      }
    }
  }
}

// MARK: - Components 
// TODO: Move to separate file

struct CustomTextField: View {
  @Binding var text: String
  let icon: String
  let placeholder: String
  
  var body: some View {
    HStack(spacing: 12) {
      Image(systemName: icon)
        .foregroundColor(.gray)
        .frame(width: 20)
      TextField(placeholder, text: $text)
    }
    .padding()
    .background(Color(.systemGray6))
    .cornerRadius(12)
    .overlay(
      RoundedRectangle(cornerRadius: 12)
        .stroke(Color(.systemGray4), lineWidth: 1)
    )
  }
}

struct CustomSecureField: View {
  @Binding var text: String
  let icon: String
  let placeholder: String
  
  var body: some View {
    HStack(spacing: 12) {
      Image(systemName: icon)
        .foregroundColor(.gray)
        .frame(width: 20)
      SecureField(placeholder, text: $text)
    }
    .padding()
    .background(Color(.systemGray6))
    .cornerRadius(12)
    .overlay(
      RoundedRectangle(cornerRadius: 12)
        .stroke(Color(.systemGray4), lineWidth: 1)
    )
  }
}
