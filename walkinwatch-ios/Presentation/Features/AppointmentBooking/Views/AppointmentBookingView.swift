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
  @State private var selectedQuickDateIndex: Int? = 0
  @State private var confirmationTimeSlot: TimeSlot?
  @EnvironmentObject private var authViewModel: AuthViewModel
  @State private var showingAuth = false
  @State private var pendingAppointmentAction: (() -> Void)?

  @State private var internalSelectedDate: Date = {
    let calendar = Calendar.current
    let now = Date()
    return calendar.date(from: calendar.dateComponents([.year, .month, .day], from: now)) ?? now
  }()

  private var clinicTimeZone: TimeZone {
    TimeZone(identifier: clinic.timezone) ?? .current
  }
  
  private var clinicCalendar: Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = clinicTimeZone
    return calendar
  }
  
  private var startOfClinicToday: Date {
    clinicCalendar.startOfDay(for: Date())
  }
  
  private var bookingHorizonDays: Int {
    max(clinic.bookingHorizonDays ?? Config.Appointments.defaultBookingHorizonDays, 0)
  }

  var selectedDate: Date {
    get { internalSelectedDate }
    set {
      if let dateWithoutTime = clinicCalendar.date(from: clinicCalendar.dateComponents([.year, .month, .day], from: newValue)) {
        internalSelectedDate = dateWithoutTime
      }
    }
  }
  
  var selectedDateBinding: Binding<Date> {
    Binding(
      get: { self.internalSelectedDate },
      set: { newValue in
        if let dateWithoutTime = clinicCalendar.date(from: clinicCalendar.dateComponents([.year, .month, .day], from: newValue)) {
          self.internalSelectedDate = dateWithoutTime
        }
      }
    )
  }

  private var timeSlots: [TimeSlot] {
    let calendar = clinicCalendar
    let selectedDateComponents = calendar.dateComponents([.year, .month, .day], from: selectedDate)

    let formatter = DateFormatter()
    formatter.calendar = calendar
    formatter.timeZone = clinicTimeZone
    formatter.dateStyle = .none
    formatter.timeStyle = .short

    let slots = clinic.availableTimeSlots?.compactMap { availableSlot -> TimeSlot? in
      guard availableSlot.isAvailable else { return nil }

      let slotComponents = calendar.dateComponents([.year, .month, .day], from: availableSlot.date)
      guard selectedDateComponents == slotComponents else { return nil }

      return TimeSlot(
        startDate: availableSlot.date,
        displayTime: formatter.string(from: availableSlot.date),
        isAvailable: true
      )
    } ?? []

    return slots.sorted { $0.startDate < $1.startDate }
  }

  private var quickSelectDates: [Date] {
    let calendar = clinicCalendar
    let start = startOfClinicToday
    let maxQuickDays = min(Config.Appointments.quickSelectDays, bookingHorizonDays + 1)
    guard maxQuickDays > 0 else { return [] }
    
    return (0..<maxQuickDays).compactMap { offset in
      calendar.date(byAdding: .day, value: offset, to: start)
    }
  }
  
  private var calendarDateRange: ClosedRange<Date> {
    let calendar = clinicCalendar
    let lowerBound = startOfClinicToday
    guard let upperBound = calendar.date(byAdding: .day, value: bookingHorizonDays, to: lowerBound) else {
      return lowerBound...lowerBound
    }
    return lowerBound...upperBound
  }
  
  private let primaryColor = Color.teal
  
  var body: some View {
    NavigationView {
      ZStack {
        AppointmentBookingContent(
          clinic: clinic,
          selectedTimeSlot: $selectedTimeSlot,
          selectedQuickDateIndex: $selectedQuickDateIndex,
          internalSelectedDate: $internalSelectedDate,
          onConfirm: { slot in
            confirmationTimeSlot = slot
          },
          viewModel: viewModel,
          timeSlots: timeSlots,
          quickSelectDates: quickSelectDates,
          calendarRange: calendarDateRange,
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
      .sheet(item: $viewModel.bookingSuccess) { success in
        BookingSuccessView(details: success) {
          viewModel.acknowledgeSuccess()
        }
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
           !slots.contains(where: { $0.id == selected.id }) {
          selectedTimeSlot = nil
        }
      }
      .onChange(of: internalSelectedDate) { newValue in
        selectedQuickDateIndex = quickSelectIndex(for: newValue)
      }
      .toolbar {
        ToolbarItem(placement: .navigationBarLeading) {
          Button("Cancel") {
            dismiss()
          }
          .foregroundColor(primaryColor)
        }
      }
      .onAppear {
        if !calendarDateRange.contains(internalSelectedDate) {
          internalSelectedDate = calendarDateRange.lowerBound
        }
        selectedQuickDateIndex = quickSelectIndex(for: internalSelectedDate)
      }
    }
  }
  
  private func playHaptic() {
    let generator = UIImpactFeedbackGenerator(style: .light)
    generator.impactOccurred()
  }

  private func quickSelectIndex(for date: Date) -> Int? {
    let calendar = clinicCalendar
    let targetComponents = calendar.dateComponents([.year, .month, .day], from: date)
    return quickSelectDates.firstIndex { candidate in
      calendar.dateComponents([.year, .month, .day], from: candidate) == targetComponents
    }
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
