//
//  EmptyAppointmentsView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import SwiftUI

struct EmptyAppointmentsView: View {
  private let primaryColor = Color.teal
  
  var body: some View {
    VStack(spacing: 20) {
      Image(systemName: "calendar.badge.plus")
        .font(.system(size: 64))
        .foregroundColor(primaryColor)
      
      Text("No Appointments")
        .font(.title3)
        .fontWeight(.semibold)
      
      Text("Your upcoming appointments will appear here")
        .font(.subheadline)
        .foregroundColor(.secondary)
        .multilineTextAlignment(.center)
      
      Text("Check back after you schedule or reschedule an appointment.")
        .font(.footnote)
        .foregroundColor(.secondary)
        .multilineTextAlignment(.center)
        .padding(.horizontal, 24)
    }
    .padding()
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color(.systemBackground))
  }
}
