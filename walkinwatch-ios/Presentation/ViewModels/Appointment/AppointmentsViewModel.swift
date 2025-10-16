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
  @Published var isCancelling = false
  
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
      self.appointments = try await AppointmentService.shared.fetchAppointments(
        clinicId: Config.REST.allClinicsToken
      )
    } catch {
      self.error = error.localizedDescription
    }
    isLoading = false
  }
  
  func cancelAppointment(_ appointment: Appointment) async {
    guard appointment.status == .scheduled else { return }
    
    isCancelling = true
    do {
      let success = try await AppointmentService.shared.cancelAppointment(appointmentId: appointment.id)
      if success {
        await forceRefresh()
      }
    } catch {
      self.error = error.localizedDescription
    }
    isCancelling = false
  }
} 
