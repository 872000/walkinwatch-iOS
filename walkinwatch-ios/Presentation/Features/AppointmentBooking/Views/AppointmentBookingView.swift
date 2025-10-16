//
//  AppointmentBookingView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-08.
//

import SwiftUI
import CoreHaptics

struct AppointmentBookingView: View {
  let clinic: Clinic
  @Environment(\.dismiss) private var dismiss
  @State private var selectedTimeSlot: TimeSlot?
  @StateObject private var viewModel = AppointmentBookingViewModel()
  @State private var selectedDateIndex = 0
  @State private var confirmationTimeSlot: TimeSlot?
  @EnvironmentObject private var authViewModel: AuthViewModel
  @State private var showingAuth = false
  @State private var pendingAppointmentAction: (() -> Void)?
  
  @State private var internalSelectedDate: Date = {
    let calendar = Calendar.current
    let now = Date()
    return calendar.date(from: calendar.dateComponents([.year, .month, .day], from: now)) ?? now
  }()
  var selectedDate: Date {
    get { internalSelectedDate }
    set {
      let calendar = Calendar.current
      if let dateWithoutTime = calendar.date(from: calendar.dateComponents([.year, .month, .day], from: newValue)) {
        internalSelectedDate = dateWithoutTime
      }
    }
  }
  
  var selectedDateBinding: Binding<Date> {
    Binding(
      get: { self.internalSelectedDate },
      set: { newValue in
        let calendar = Calendar.current
        if let dateWithoutTime = calendar.date(from: calendar.dateComponents([.year, .month, .day], from: newValue)) {
          self.internalSelectedDate = dateWithoutTime
        }
      }
    )
  }
  
  private var timeSlots: [TimeSlot] {
    let calendar = Calendar.current
    let selectedDateComponents = calendar.dateComponents([.year, .month, .day], from: selectedDate)
    
    return clinic.availableTimeSlots?.compactMap { availableSlot -> TimeSlot? in
      guard availableSlot.isAvailable != false else { return nil }

      let slotDateComponents = calendar.dateComponents([.year, .month, .day], from: availableSlot.date)
      
      guard selectedDateComponents == slotDateComponents else { return nil }
      
      return TimeSlot(
        time: availableSlot.time,
        isAvailable: availableSlot.isAvailable
      )
    } ?? []
  }
  
  private var nextSevenDays: [Date] {
    (0...6).map { Calendar.current.date(byAdding: .day, value: $0, to: Date()) ?? Date() }
  }
  
  private let primaryColor = Color.teal
  
  var body: some View {
    NavigationView {
      ZStack {
        AppointmentBookingContent(
          clinic: clinic,
          selectedTimeSlot: $selectedTimeSlot,
          selectedDateIndex: $selectedDateIndex,
          internalSelectedDate: $internalSelectedDate,
          onConfirm: { slot in
            confirmationTimeSlot = slot
          },
          viewModel: viewModel,
          timeSlots: timeSlots,
          nextSevenDays: nextSevenDays,
          onHaptic: playHaptic
        )
        
        if let toast = viewModel.toast {
          VStack {
            ToastView(toast: toast) {
              viewModel.toast = nil
            }
            Spacer()
          }
          .transition(.move(edge: .top))
        }
      }
      .navigationTitle("Book Appointment")
      .navigationBarTitleDisplayMode(.inline)
      .sheet(item: $confirmationTimeSlot) { timeSlot in
        BookingConfirmationSheet(
          clinic: clinic,
          date: selectedDate,
          timeSlot: timeSlot,
          viewModel: viewModel,
          isPresented: Binding(
            get: { confirmationTimeSlot != nil },
            set: { newValue in
              if !newValue {
                confirmationTimeSlot = nil
              }
            }
          ),
          onBookingAttempt: handleAppointmentBooking
        )
      }
      .onChange(of: viewModel.shouldDismissSheet) { shouldDismiss in
        if shouldDismiss {
          confirmationTimeSlot = nil
          viewModel.shouldDismissSheet = false
        }
      }
      .onChange(of: viewModel.shouldDismissBookingView) { shouldDismiss in
        if shouldDismiss {
          dismiss()
          viewModel.shouldDismissBookingView = false
        }
      }
      .sheet(isPresented: $showingAuth) {
        AuthView(isAuthenticated: .constant(authViewModel.currentUser != nil)) {
          showingAuth = false
          if authViewModel.currentUser != nil {
            pendingAppointmentAction?()
            pendingAppointmentAction = nil
          }
        }
        .environmentObject(authViewModel)
      }
      .onChange(of: timeSlots) { slots in
        if let selected = selectedTimeSlot,
           !slots.contains(where: { $0.time == selected.time }) {
          selectedTimeSlot = nil
        }
      }
      .toolbar {
        ToolbarItem(placement: .navigationBarLeading) {
          Button("Cancel") {
            dismiss()
          }
          .foregroundColor(primaryColor)
        }
      }
    }
  }
  
  private func playHaptic() {
    let generator = UIImpactFeedbackGenerator(style: .light)
    generator.impactOccurred()
  }
  
  private func handleAppointmentBooking(action: @escaping () -> Void) {
    if authViewModel.currentUser == nil {
      pendingAppointmentAction = action
      showingAuth = true
    } else {
      action()
    }
  }
}
