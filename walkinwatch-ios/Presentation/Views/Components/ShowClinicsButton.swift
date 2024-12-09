//
//  ShowClinicsButton.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-27.
//

import SwiftUI

struct ShowClinicsButton: View {
  let action: () -> Void
  private let primaryColor = Color.teal
  
  var body: some View {
    Button(action: action) {
      HStack(spacing: 8) {
        Image(systemName: "chevron.up")
          .font(.system(size: 16, weight: .semibold))
        Text("Show Clinic List")
          .font(.system(size: 16, weight: .semibold))
      }
      .frame(height: 44)
      .padding(.horizontal, 20)
      .background(
        RoundedRectangle(cornerRadius: 22)
          .fill(Color(.systemBackground))
          .shadow(color: primaryColor.opacity(0.15), radius: 8, x: 0, y: 4)
      )
      .overlay(
        RoundedRectangle(cornerRadius: 22)
          .stroke(primaryColor.opacity(0.3), lineWidth: 1)
      )
      .foregroundColor(primaryColor)
    }
    .position(x: UIScreen.main.bounds.width / 2, y: UIScreen.main.bounds.height - 120)
    .transition(.move(edge: .bottom))
  }
} 
