//
//  SearchBarView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-27.
//

import SwiftUI

enum SearchBarLayout {
  static let barHeight: CGFloat = 46
  static let topPadding: CGFloat = 8
  static let horizontalPadding: CGFloat = 16
  static let panelGapWhenActive: CGFloat = 2
}

struct SearchBarView: View {
  @Binding var searchText: String
  @Binding var isSearchActive: Bool
  @Binding var showingPanel: Bool
  @Binding var panelHeight: CGFloat
  @Binding var showingFilters: Bool
  @Binding var isAuthenticated: Bool
  @Binding var showingAccount: Bool
  @EnvironmentObject var authViewModel: AuthViewModel

  private let primaryColor = Color.teal
  private let collapsedPanelHeight: CGFloat = 300
  private let animation: Animation = .spring(response: 0.4, dampingFraction: 0.8)
  private let internalHorizontalPadding: CGFloat = 12
  
  var body: some View {
    HStack(spacing: 0) {
      HStack {
        Image(systemName: isSearchActive ? "arrow.backward" : "magnifyingglass")
          .foregroundColor(primaryColor)
          .padding(.leading, 12)
          .onTapGesture {
            if isSearchActive {
              withAnimation(animation) {
                isSearchActive = false
                searchText = ""
                showingPanel = true
                panelHeight = collapsedPanelHeight
                showingFilters = false
              }
              UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                              to: nil, from: nil, for: nil)
            }
          }
        
        TextField("Search clinics...", text: $searchText, onEditingChanged: { editing in
          isSearchActive = editing
          if editing {
            withAnimation(animation) {
              showingPanel = true
              panelHeight = UIScreen.main.bounds.height
              showingFilters = true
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
    .frame(height: SearchBarLayout.barHeight)
    .padding(.horizontal, internalHorizontalPadding)
    .background(
      Color(.systemBackground)
        .clipShape(Capsule())
        .shadow(color: primaryColor.opacity(0.15), radius: 10, x: 0, y: 5)
    )
  }
}
