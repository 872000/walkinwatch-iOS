//
//  AppointmentBookingViewModel.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-08.
//

import Foundation
import SwiftUI

struct BookingSuccessDetails: Identifiable, Equatable {
  let id = UUID()
  let clinicName: String
  let clinicAddress: String
  let dateText: String
  let timeText: String
  let timezoneLabel: String
  let startDate: Date
  let endDate: Date
  let timezoneIdentifier: String
}

@MainActor
class AppointmentBookingViewModel: ObservableObject {
  @Published var isLoading = false
  @Published var toast: Toast?
  @Published var shouldDismissSheet = false
  @Published var shouldDismissBookingView = false
  @Published var bookingSuccess: BookingSuccessDetails?
  
  func bookAppointment(clinic: Clinic, slot: TimeSlot, date: Date) {
    isLoading = true
    
    Task { @MainActor in
      do {
        _ = try await AppointmentService.shared.bookAppointment(
          clinicId: clinic.id,
          startTime: slot.startDate
        )
        NotificationCenter.default.post(name: .appointmentStatusUpdated, object: nil)
        shouldDismissSheet = true
        toast = nil
        bookingSuccess = BookingSuccessDetailsFactory.makeDetails(
          for: clinic,
          slot: slot,
          appointmentDate: date
        )
      } catch AppointmentError.authenticationRequired {
        shouldDismissSheet = true
        toast = Toast(message: "Please sign in to book an appointment", type: .error)
      } catch AppointmentError.bookingFailed(let message) {
        shouldDismissSheet = true
        toast = Toast(message: message, type: .error)
      } catch {
        shouldDismissSheet = true
        toast = Toast(message: "An unexpected error occurred. Please try again.", type: .error)
      }
      isLoading = false
    }
  }

  func acknowledgeSuccess() {
    bookingSuccess = nil
    shouldDismissBookingView = true
  }

}

enum BookingSuccessDetailsFactory {
  static func makeDetails(for clinic: Clinic, slot: TimeSlot, appointmentDate: Date) -> BookingSuccessDetails {
    let timeZone = TimeZone(identifier: clinic.timezone) ?? .current

    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = timeZone

    let endDate = calendar.date(byAdding: .minute, value: Config.Appointments.defaultDurationMinutes, to: slot.startDate)
      ?? slot.startDate.addingTimeInterval(Double(Config.Appointments.defaultDurationMinutes) * 60)

    let dateFormatter = DateFormatter()
    dateFormatter.timeZone = timeZone
    dateFormatter.locale = .current
    dateFormatter.dateStyle = .full
    dateFormatter.timeStyle = .none

    let timeFormatter = DateFormatter()
    timeFormatter.timeZone = timeZone
    timeFormatter.locale = .current
    timeFormatter.dateStyle = .none
    timeFormatter.timeStyle = .short

    let formattedDate = dateFormatter.string(from: appointmentDate)
    let formattedTime = timeFormatter.string(from: slot.startDate)
    let timezoneLabel = timeZone.localizedName(for: .shortStandard, locale: .current)
      ?? timeZone.localizedName(for: .shortDaylightSaving, locale: .current)
      ?? timeZone.abbreviation()
      ?? timeZone.identifier

    return BookingSuccessDetails(
      clinicName: clinic.name,
      clinicAddress: clinic.address,
      dateText: formattedDate,
      timeText: formattedTime,
      timezoneLabel: timezoneLabel,
      startDate: slot.startDate,
      endDate: endDate,
      timezoneIdentifier: timeZone.identifier
    )
  }
}
