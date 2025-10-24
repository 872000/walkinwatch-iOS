//
//  AppointmentsViewModel.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-08.
//

import Foundation

@MainActor
class AppointmentsViewModel: ObservableObject {
  @Published var appointments: [Appointment]?
  @Published var isLoading = false
  @Published var error: String?
  @Published var cancellingAppointmentId: String?
  
  init() {
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleAppointmentStatusUpdate),
      name: .appointmentStatusUpdated,
      object: nil
    )
  }
  
  deinit {
    NotificationCenter.default.removeObserver(self)
  }
  
  @objc private func handleAppointmentStatusUpdate() {
    Task {
      await forceRefresh()
    }
  }
  
  func forceRefresh() async {
    isLoading = true
    do {
      self.error = nil
      self.appointments = try await AppointmentService.shared.fetchAppointments(
        clinicId: Config.REST.allClinicsToken
      )
    } catch AppointmentError.authenticationRequired {
      self.error = AppointmentError.authenticationRequired.localizedDescription
    } catch {
      self.error = error.localizedDescription
    }
    isLoading = false
  }
  
  func cancelAppointment(_ appointment: Appointment) async {
    guard appointment.status == .scheduled, cancellingAppointmentId == nil else { return }
    
    cancellingAppointmentId = appointment.id
    defer { cancellingAppointmentId = nil }
    
    do {
      let success = try await AppointmentService.shared.cancelAppointment(appointmentId: appointment.id)
      if success {
        await forceRefresh()
      }
    } catch AppointmentError.authenticationRequired {
      self.error = AppointmentError.authenticationRequired.localizedDescription
    } catch AppointmentError.cancellationFailed(let message) {
      self.error = message
    } catch {
      self.error = error.localizedDescription
    }
  }
}
