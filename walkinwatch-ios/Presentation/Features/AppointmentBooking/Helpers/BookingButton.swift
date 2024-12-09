//
//  BookingButton.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import SwiftUI

struct BookingButton: View {
  let isEnabled: Bool
  let isLoading: Bool
  let action: () -> Void
  private let primaryColor = Color.teal
  
  var body: some View {
    Button(action: action) {
      HStack {
        if isLoading {
          ProgressView()
            .tint(.white)
        } else {
          Text("Confirm Booking")
            .fontWeight(.semibold)
          Image(systemName: "arrow.right")
        }
      }
      .frame(maxWidth: .infinity)
      .frame(height: 56)
      .background(isEnabled ? primaryColor : Color.gray.opacity(0.3))
      .foregroundColor(.white)
      .cornerRadius(16)
      .shadow(color: isEnabled ? primaryColor.opacity(0.3) : .clear, radius: 8, y: 4)
    }
    .disabled(!isEnabled || isLoading)
  }
}