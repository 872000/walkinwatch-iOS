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
  let createdBy: String
  let startTime: Date
  let durationMinutes: Int
  let status: AppointmentStatus
  let waitTime: Int?
  let providerId: String?
  let reasonCode: String?
  let notes: String?
  let contactInfo: String?
  let patientName: String?
  let providerName: String?
  let checkInTime: Date?
  let serviceStartTime: Date?
  let createdAt: Date
  let updatedAt: Date

  var timeSlotDescription: String {
    Appointment.timeFormatter.string(from: startTime)
  }

  var dayDescription: String {
    Appointment.dateFormatter.string(from: startTime)
  }

  private static let timeFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.locale = Locale.current
    formatter.timeStyle = .short
    formatter.dateStyle = .none
    return formatter
  }()

  private static let dateFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.locale = Locale.current
    formatter.dateStyle = .medium
    formatter.timeStyle = .none
    return formatter
  }()
}

enum AppointmentStatus: String, Codable, CaseIterable {
  case scheduled = "SCHEDULED"
  case checkedIn = "CHECKED_IN"
  case inSession = "IN_SESSION"
  case completed = "COMPLETED"
  case cancelled = "CANCELLED"
  case noShow = "NO_SHOW"
  
  var displayText: String {
    switch self {
    case .scheduled: return "Upcoming"
    case .checkedIn: return "Checked in"
    case .inSession: return "In session"
    case .completed: return "Completed"
    case .cancelled: return "Cancelled"
    case .noShow: return "No show"
    }
  }
  
  var color: Color {
    switch self {
    case .scheduled: return .blue
    case .checkedIn: return .orange
    case .inSession: return .purple
    case .completed: return .green
    case .cancelled: return .red
    case .noShow: return .gray
    }
  }
}
