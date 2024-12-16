//
//  AppointmentCard.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import SwiftUI
import CoreImage.CIFilterBuiltins

struct AppointmentCard: View {
  let appointment: Appointment
  @EnvironmentObject private var viewModel: AppointmentsViewModel
  @State private var showingCancelAlert = false
  @State private var showingCheckInQR = false
  @State private var showingStartServiceQR = false
  private let primaryColor = Color.teal
  
  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      HStack {
        StatusBadge(status: appointment.status)
        Spacer()
        Text(appointment.date.formatted(date: .abbreviated, time: .omitted))
          .font(.subheadline)
          .foregroundColor(.secondary)
      }
      .padding()
      
      Divider()
      
      VStack(alignment: .leading, spacing: 16) {
        HStack(spacing: 12) {
          Image(systemName: "clock.fill")
            .foregroundColor(primaryColor)
          Text(appointment.timeSlot)
            .font(.headline)
          Spacer()
        }
        
        HStack(spacing: 12) {
          Image(systemName: "building.2.fill")
            .foregroundColor(primaryColor)
          Text("Clinic Name")
            .font(.subheadline)
            .foregroundColor(.secondary)
        }
        
        if appointment.status == .scheduled {
          let today = Calendar.current.startOfDay(for: Date())
          let appointmentDate = Calendar.current.startOfDay(for: appointment.date)
          
          if today == appointmentDate {
            VStack(spacing: 12) {
              HStack(spacing: 0) {
                Circle()
                  .fill(appointment.checkInTime == nil ? Color.blue : Color.green)
                  .frame(width: 24, height: 24)
                  .overlay {
                    if appointment.checkInTime != nil {
                      Image(systemName: "checkmark")
                        .foregroundColor(.white)
                    } else {
                      Text("1")
                        .foregroundColor(.white)
                        .font(.caption.bold())
                    }
                  }
                
                Rectangle()
                  .fill(appointment.checkInTime == nil ? Color.gray.opacity(0.3) : (appointment.serviceStartTime == nil ? Color.blue : Color.green))
                  .frame(height: 2)
                
                Circle()
                  .fill(appointment.checkInTime == nil ? Color.gray.opacity(0.3) : (appointment.serviceStartTime == nil ? Color.blue : Color.green))
                  .frame(width: 24, height: 24)
                  .overlay {
                    if appointment.serviceStartTime != nil {
                      Image(systemName: "checkmark")
                        .foregroundColor(.white)
                    } else {
                      Text("2")
                        .foregroundColor(.white)
                        .font(.caption.bold())
                    }
                  }
              }
              .padding(.horizontal, 40)
              
              HStack {
                Text("Check-in")
                  .font(.caption)
                  .foregroundColor(appointment.checkInTime == nil ? .primary : .green)
                Spacer()
                Text("Start Service")
                  .font(.caption)
                  .foregroundColor(appointment.checkInTime == nil ? .secondary : (appointment.serviceStartTime == nil ? .primary : .green))
              }
              .padding(.horizontal, 24)
              
              if appointment.checkInTime == nil {
                Button(action: { showingCheckInQR = true }) {
                  HStack {
                    Spacer()
                    Image(systemName: "qrcode.viewfinder")
                    Text("Scan Check-in QR")
                    Spacer()
                  }
                  .frame(height: 44)
                  .background(Color.blue)
                  .foregroundColor(.white)
                  .cornerRadius(8)
                }
              } else if appointment.serviceStartTime == nil {
                Button(action: { showingStartServiceQR = true }) {
                  HStack {
                    Spacer()
                    Image(systemName: "qrcode.viewfinder")
                    Text("Scan Start Service QR")
                    Spacer()
                  }
                  .frame(height: 44)
                  .background(Color.blue)
                  .foregroundColor(.white)
                  .cornerRadius(8)
                }
              }
              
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
        }
      }
      .padding()
    }
    .background(
      RoundedRectangle(cornerRadius: 16)
        .fill(Color(.systemBackground))
        .shadow(color: primaryColor.opacity(0.1), radius: 8, y: 4)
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
    .sheet(isPresented: $showingCheckInQR) {
      QRScannerView(appointmentId: appointment.id, scanType: .checkIn)
    }
    .sheet(isPresented: $showingStartServiceQR) {
      QRScannerView(appointmentId: appointment.id, scanType: .startService)
    }
  }
}