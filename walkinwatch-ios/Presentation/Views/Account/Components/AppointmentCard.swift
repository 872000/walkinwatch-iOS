//
//  AppointmentCard.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import SwiftUI

struct AppointmentCard: View {
  let appointment: Appointment
  @EnvironmentObject private var viewModel: AppointmentsViewModel
  @State private var showingCancelAlert = false
  
  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      // Header with status badge
      HStack {
        StatusBadge(status: appointment.status)
        Spacer()
        Text(appointment.date.formatted(date: .abbreviated, time: .omitted))
          .font(.subheadline)
          .foregroundColor(.secondary)
      }
      .padding()
      
      Divider()
      
      // Main content
      VStack(alignment: .leading, spacing: 16) {
        // Time slot
        HStack(spacing: 12) {
          Image(systemName: "clock.fill")
            .foregroundColor(.blue)
          Text(appointment.timeSlot)
            .font(.headline)
          Spacer()
        }
        
        // Clinic info
        HStack(spacing: 12) {
          Image(systemName: "building.2.fill")
            .foregroundColor(.blue)
          Text("Clinic Name")
            .font(.subheadline)
            .foregroundColor(.secondary)
        }
        
        // Cancel button (only for scheduled appointments)
        if appointment.status == .scheduled {
          Button(action: { showingCancelAlert = true }) {
            HStack {
              Spacer()
              if viewModel.isCancelling {
                ProgressView()
                  .tint(.red)
              } else {
                Text("Cancel Appointment")
              }
              Spacer()
            }
            .frame(height: 44)
            .background(Color.red.opacity(0.1))
            .foregroundColor(.red)
            .cornerRadius(8)
          }
          .disabled(viewModel.isCancelling)
        }
      }
      .padding()
    }
    .background(
      RoundedRectangle(cornerRadius: 16)
        .fill(Color(.systemBackground))
        .shadow(color: .black.opacity(0.1), radius: 8, y: 4)
    )
    .alert("Cancel Appointment", isPresented: $showingCancelAlert) {
      Button("Cancel Appointment", role: .destructive) {
        Task {
          await viewModel.cancelAppointment(appointment)
        }
      }
      Button("Keep Appointment", role: .cancel) {}
    } message: {
      Text("Are you sure you want to cancel this appointment? This action cannot be undone.")
    }
  }
}