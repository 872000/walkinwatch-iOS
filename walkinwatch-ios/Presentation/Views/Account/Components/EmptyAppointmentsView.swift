//
//  EmptyAppointmentsView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import SwiftUI

struct EmptyAppointmentsView: View {
  var body: some View {
    VStack(spacing: 20) {
      Image(systemName: "calendar.badge.plus")
        .font(.system(size: 64))
        .foregroundColor(.blue)
      
      Text("No Appointments")
        .font(.title3)
        .fontWeight(.semibold)
      
      Text("Your upcoming appointments will appear here")
        .font(.subheadline)
        .foregroundColor(.secondary)
        .multilineTextAlignment(.center)
      
      NavigationLink(destination: Text("Book Appointment")) {
        Label("Book an Appointment", systemImage: "plus")
          .font(.headline)
          .foregroundColor(.white)
          .frame(maxWidth: .infinity)
          .frame(height: 50)
          .background(
            LinearGradient(
              colors: [.blue, .blue.opacity(0.8)],
              startPoint: .top,
              endPoint: .bottom
            )
          )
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