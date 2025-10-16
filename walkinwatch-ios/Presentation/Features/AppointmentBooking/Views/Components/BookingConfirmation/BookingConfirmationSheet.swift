//
//  BookingConfirmationSheet.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import SwiftUI

struct BookingConfirmationSheet: View {
  let clinic: Clinic
  let date: Date
  let timeSlot: TimeSlot
  @ObservedObject var viewModel: AppointmentBookingViewModel
  @Binding var isPresented: Bool
  @Environment(\.dismiss) private var dismiss
  let onBookingAttempt: ((@escaping () -> Void) -> Void)?
  private let primaryColor = Color.teal
  
  var body: some View {
    NavigationView {
      BookingConfirmationContent(
        clinic: clinic,
        date: date,
        timeSlot: timeSlot,
        viewModel: viewModel,
        isPresented: $isPresented,
        onBookingAttempt: onBookingAttempt
      )
      .navigationTitle("Confirm Booking")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .navigationBarLeading) {
          if !viewModel.isLoading {
            Button("Cancel") {
              dismiss()
            }
            .foregroundColor(primaryColor)
          }
        }
      }
      .interactiveDismissDisabled(viewModel.isLoading)
    }
  }
}

struct BookingConfirmationContent: View {
  let clinic: Clinic
  let date: Date
  let timeSlot: TimeSlot
  @ObservedObject var viewModel: AppointmentBookingViewModel
  @Binding var isPresented: Bool
  let onBookingAttempt: ((@escaping () -> Void) -> Void)?
  
  var body: some View {
    ScrollView {
      VStack(spacing: 32) {
        AppointmentDetailsView(date: date, timeSlot: timeSlot, clinicTimezone: clinic.timezone)
        ClinicDetailsView(clinic: clinic)
        
        BookingConfirmButton(
          viewModel: viewModel,
          clinic: clinic,
          date: date,
          timeSlot: timeSlot,
          isPresented: $isPresented,
          onBookingAttempt: onBookingAttempt
        )
      }
      .padding()
    }
  }
}

struct BookingConfirmButton: View {
  @ObservedObject var viewModel: AppointmentBookingViewModel
  let clinic: Clinic
  let date: Date
  let timeSlot: TimeSlot
  @Binding var isPresented: Bool
  let onBookingAttempt: ((@escaping () -> Void) -> Void)?
  private let primaryColor = Color.teal
  
  var body: some View {
    Button(action: handleBooking) {
      HStack {
        if viewModel.isLoading {
          ProgressView()
            .progressViewStyle(CircularProgressViewStyle(tint: .white))
        } else {
          Text("Confirm Appointment")
            .fontWeight(.semibold)
          Image(systemName: "checkmark.circle.fill")
        }
      }
      .frame(maxWidth: .infinity)
      .frame(height: 56)
      .background(viewModel.isLoading ? primaryColor.opacity(0.8) : primaryColor)
      .foregroundColor(.white)
      .cornerRadius(16)
    }
    .disabled(viewModel.isLoading)
    .shadow(color: primaryColor.opacity(0.3), radius: 8, y: 4)
  }
  
  private func handleBooking() {
    let bookingAction = {
      viewModel.bookAppointment(
        clinic: clinic,
        slot: timeSlot,
        date: date
      )
    }
    
    if let handler = onBookingAttempt {
      isPresented = false
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
        handler(bookingAction)
      }
    } else {
      bookingAction()
    }
  }
}
