//
//  ErrorView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import SwiftUI

struct ErrorView: View {
  let message: String
  @EnvironmentObject private var viewModel: AppointmentsViewModel
  
  var body: some View {
    VStack(spacing: 20) {
      Image(systemName: "exclamationmark.triangle.fill")
        .font(.system(size: 64))
        .foregroundColor(.red)
      
      Text("Unable to Load Appointments")
        .font(.title3)
        .fontWeight(.semibold)
      
      Text(message)
        .font(.subheadline)
        .foregroundColor(.secondary)
        .multilineTextAlignment(.center)
      
      Button(action: {
        Task {
          await viewModel.forceRefresh()
        }
      }) {
        Label("Try Again", systemImage: "arrow.clockwise")
          .font(.headline)
          .foregroundColor(.white)
          .frame(maxWidth: .infinity)
          .frame(height: 50)
          .background(Color.blue)
          .cornerRadius(12)
          .shadow(color: .blue.opacity(0.3), radius: 8, y: 4)
      }
      .padding(.top, 10)
      .padding(.horizontal, 40)
    }
    .padding()
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color(.systemBackground))
  }
}
