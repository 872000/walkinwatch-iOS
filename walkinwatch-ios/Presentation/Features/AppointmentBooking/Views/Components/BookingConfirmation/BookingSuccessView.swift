//
//  BookingSuccessView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2025-10-16.
//

import SwiftUI

struct BookingSuccessView: View {
  let details: BookingSuccessDetails
  let onDismiss: () -> Void
  private let primaryColor = Color.teal
  
  var body: some View {
    NavigationView {
      VStack(spacing: 32) {
        successHeader
        appointmentSummary
        clinicSummary
        
        Spacer()
        
        Button(action: onDismiss) {
          Text("Done")
            .font(.headline)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(primaryColor)
            .foregroundColor(.white)
            .cornerRadius(16)
            .shadow(color: primaryColor.opacity(0.25), radius: 8, y: 4)
        }
        
        Text("You can review or manage this visit from My Appointments.")
          .font(.footnote)
          .foregroundColor(.secondary)
          .multilineTextAlignment(.center)
      }
      .padding(24)
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
      .background(Color(.systemGroupedBackground).ignoresSafeArea())
      .navigationTitle("Appointment Confirmed")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Close") {
            onDismiss()
          }
          .foregroundColor(primaryColor)
        }
      }
    }
  }
  
  private var successHeader: some View {
    VStack(spacing: 16) {
      Image(systemName: "checkmark.circle.fill")
        .resizable()
        .scaledToFit()
        .frame(width: 72, height: 72)
        .foregroundColor(primaryColor)
        .shadow(color: primaryColor.opacity(0.35), radius: 10, y: 6)
      
      Text("You're booked!")
        .font(.title2.weight(.semibold))
      
      Text("We’ve reserved your visit and notified the clinic.")
        .font(.subheadline)
        .foregroundColor(.secondary)
        .multilineTextAlignment(.center)
    }
  }
  
  private var appointmentSummary: some View {
    VStack(alignment: .leading, spacing: 16) {
      Label {
        VStack(alignment: .leading, spacing: 4) {
          Text(details.dateText)
            .font(.headline)
          Text("\(details.timeText) · \(details.timezoneLabel)")
            .font(.subheadline)
            .foregroundColor(.secondary)
        }
      } icon: {
        Image(systemName: "calendar")
          .foregroundColor(primaryColor)
      }
      
      Divider()
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(20)
    .background(
      RoundedRectangle(cornerRadius: 20, style: .continuous)
        .fill(Color(.systemBackground))
        .shadow(color: Color.black.opacity(0.05), radius: 12, y: 6)
    )
  }
  
  private var clinicSummary: some View {
    VStack(alignment: .leading, spacing: 16) {
      Label {
        VStack(alignment: .leading, spacing: 4) {
          Text(details.clinicName)
            .font(.headline)
          Text(details.clinicAddress)
            .font(.subheadline)
            .foregroundColor(.secondary)
        }
      } icon: {
        Image(systemName: "building.2.fill")
          .foregroundColor(primaryColor)
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(20)
    .background(
      RoundedRectangle(cornerRadius: 20, style: .continuous)
        .fill(Color(.systemBackground))
        .shadow(color: Color.black.opacity(0.05), radius: 12, y: 6)
    )
  }
}
