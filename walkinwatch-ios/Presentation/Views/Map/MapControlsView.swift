//
//  MapControlsView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-28.
//

import SwiftUI

struct MapControlsView: View {
  @Binding var showingFilters: Bool
  @Binding var showingPanel: Bool
  @Binding var panelHeight: CGFloat
  let onLocationButtonTapped: () -> Void
  private let primaryColor = Color.teal
  
  var body: some View {
    VStack(spacing: 8) {
      Button(action: {
        withAnimation(.spring()) {
          showingFilters.toggle()
          if showingFilters {
            showingPanel = true
            panelHeight = UIScreen.main.bounds.height * 0.7
          }
        }
      }) {
        Image(systemName: "line.3.horizontal.decrease")
          .font(.system(size: 20, weight: .medium))
          .foregroundColor(showingFilters ? .white : .black)
          .frame(width: 44, height: 44)
          .background(
            RoundedRectangle(cornerRadius: 14)
              .fill(showingFilters ? primaryColor : Color(.systemBackground))
          )
          .overlay(
            RoundedRectangle(cornerRadius: 14)
              .stroke(Color(.systemGray5), lineWidth: 1)
          )
          .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
      }
      
      Button(action: onLocationButtonTapped) {
        Image(systemName: "location.fill")
          .font(.system(size: 20, weight: .medium))
          .foregroundColor(.black)
          .frame(width: 44, height: 44)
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
