//
//  ShowClinicsButton.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-27.
//

import SwiftUI

struct ShowClinicsButton: View {
  let action: () -> Void
  
  var body: some View {
    Button(action: action) {
      HStack(spacing: 8) {
        Image(systemName: "chevron.up")
          .font(.system(size: 16, weight: .semibold))
        Text("Show Clinics")
          .font(.system(size: 16, weight: .semibold))
      }
      .frame(height: 44)
      .padding(.horizontal, 20)
      .background(
        RoundedRectangle(cornerRadius: 22)
          .fill(Color(.systemBackground))
          .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
      )
      .overlay(
        RoundedRectangle(cornerRadius: 22)
          .stroke(Color(.systemGray5), lineWidth: 1)
      )
      .foregroundColor(.primary)
    }
    .position(x: UIScreen.main.bounds.width / 2, y: UIScreen.main.bounds.height - 120)
    .transition(.move(edge: .bottom))
  }
} 
