//
//  AppointmentBookingViewModel.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-08.
//

import Foundation
import SwiftUI

@MainActor
class AppointmentBookingViewModel: ObservableObject {
  @Published var isLoading = false
  @Published var toast: Toast?
  @Published var shouldDismissSheet = false
  @Published var shouldDismissBookingView = false
  
  func bookAppointment(clinicId: String, date: Date, timeSlot: String) {
    isLoading = true
    
    Task {
      do {
        _ = try await AppointmentService.shared.bookAppointment(
          clinicId: clinicId,
          date: date,
          timeSlot: timeSlot
        )
        NotificationCenter.default.post(name: .appointmentStatusUpdated, object: nil)
        self.shouldDismissSheet = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
          self.toast = Toast(message: "Appointment booked successfully!", type: .success)
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
          self.shouldDismissBookingView = true
        }
      } catch AppointmentError.authenticationRequired {
        self.shouldDismissSheet = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
          self.toast = Toast(message: "Please sign in to book an appointment", type: .error)
        }
      } catch AppointmentError.bookingFailed(let message) {
        self.shouldDismissSheet = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
          self.toast = Toast(message: message, type: .error)
        }
      } catch {
        self.shouldDismissSheet = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
          self.toast = Toast(message: "An unexpected error occurred. Please try again.", type: .error)
        }
      }
      self.isLoading = false
    }
  }
} 
