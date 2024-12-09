//
//  SearchBarView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-27.
//

import SwiftUI

struct SearchBarView: View {
  @Binding var searchText: String
  @Binding var isSearchActive: Bool
  @Binding var showingPanel: Bool
  @Binding var panelHeight: CGFloat
  @Binding var isAuthenticated: Bool
  @Binding var showingAccount: Bool
  @EnvironmentObject var authViewModel: AuthViewModel
  
  private let primaryColor = Color.teal
  
  var body: some View {
    HStack(spacing: 0) {
      HStack {
        Image(systemName: isSearchActive ? "arrow.backward" : "magnifyingglass")
          .foregroundColor(primaryColor)
          .padding(.leading, 12)
          .onTapGesture {
            if isSearchActive {
              isSearchActive = false
              searchText = ""
              showingPanel = true
              panelHeight = 300
              UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                              to: nil, from: nil, for: nil)
            }
          }
        
        TextField("Search clinics...", text: $searchText, onEditingChanged: { editing in
          isSearchActive = editing
          if editing {
            withAnimation(.spring()) {
              showingPanel = true
              panelHeight = UIScreen.main.bounds.height * 0.69
            }
          }
        })
        .autocapitalization(.none)
        .disableAutocorrection(true)
        
        if !searchText.isEmpty {
          Button(action: {
            searchText = ""
          }) {
            Image(systemName: "xmark.circle.fill")
              .foregroundColor(primaryColor.opacity(0.6))
              .padding(.trailing, 8)
          }
        }
      }
      
      Rectangle()
        .fill(primaryColor.opacity(0.2))
        .frame(width: 1, height: 24)
        .padding(.horizontal, 8)
      
      Button(action: {
        if isAuthenticated {
          showingAccount = true
        } else {
          showingAccount = true
        }
      }) {
        Image(systemName: isAuthenticated ? "person.circle.fill" : "person.circle")
          .resizable()
          .frame(width: 30, height: 30)
          .foregroundColor(primaryColor)
          .padding(.trailing, 12)
      }
    }
    .frame(height: 46)
    .background(
      Color(.systemBackground)
        .clipShape(Capsule())
        .shadow(color: primaryColor.opacity(0.15), radius: 10, x: 0, y: 5)
    )
    .padding(.horizontal)
    .padding(.top, 8)
  }
}
