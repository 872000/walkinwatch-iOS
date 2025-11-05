//
//  MapControlsView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-28.
//

import SwiftUI

struct MapControlsView: View {
  let onLocationButtonTapped: () -> Void
  private let buttonSize: CGFloat = 44
  
  var body: some View {
    VStack(spacing: 8) {
      Button(action: onLocationButtonTapped) {
        Image(systemName: "location.fill")
          .font(.system(size: 20, weight: .medium))
          .foregroundColor(.black)
          .frame(width: buttonSize, height: buttonSize)
          .background(
            RoundedRectangle(cornerRadius: 14)
              .fill(Color(.systemBackground))
          )
          .overlay(
            RoundedRectangle(cornerRadius: 14)
              .stroke(Color(.systemGray5), lineWidth: 1)
          )
          .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
      }
    }
  }
} 
