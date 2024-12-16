//
//  Appointment.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import Foundation
import SwiftUI

struct Appointment: Identifiable, Codable {
    let id: String
    let clinicId: String
    let userId: String
    let date: Date
    let timeSlot: String
    let status: AppointmentStatus
    let checkInTime: Date?
    let serviceStartTime: Date?
    let createdAt: Date
    let updatedAt: Date
}

enum AppointmentStatus: String, Codable, CaseIterable {
  case scheduled = "SCHEDULED"
  case completed = "COMPLETED"
  case cancelled = "CANCELLED"
  
  var displayText: String {
    switch self {
    case .scheduled: return "Upcoming"
    case .completed: return "Completed"
    case .cancelled: return "Cancelled"
    }
  }
  
  var color: Color {
    switch self {
    case .scheduled: return .blue
    case .completed: return .green
    case .cancelled: return .red
    }
  }
} 
