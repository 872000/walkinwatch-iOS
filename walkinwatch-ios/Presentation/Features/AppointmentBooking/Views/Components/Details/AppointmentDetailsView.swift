//
//  AppointmentDetailsView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import SwiftUI

struct AppointmentDetailsView: View {
  let date: Date
  let timeSlot: TimeSlot
  
  var body: some View {
    VStack(spacing: 20) {
      Text("Appointment Details")
        .font(.headline)
        .foregroundColor(.secondary)
      
      VStack(spacing: 12) {
        Text(date.formatted(.dateTime.weekday(.wide)))
          .font(.title3)
          .foregroundColor(.secondary)
        
        Text(date.formatted(.dateTime.month().day()))
          .font(.system(size: 34, weight: .bold))
        
        Text(timeSlot.time)
          .font(.title2)
          .foregroundColor(.blue)
          .padding(.vertical, 8)
          .padding(.horizontal, 16)
          .background(Color.blue.opacity(0.1))
          .cornerRadius(12)
      }
    }
    .frame(maxWidth: .infinity)
    .padding(24)
    .background(
      RoundedRectangle(cornerRadius: 20)
        .fill(.ultraThinMaterial)
    )
    .overlay(
      RoundedRectangle(cornerRadius: 20)
        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
    )
  }
}