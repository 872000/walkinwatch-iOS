//
//  AppointmentDetailsView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import SwiftUI

struct AppointmentDetailsView: View {
  let date: Date
  let timeSlot: TimeSlot
  let clinicTimezone: String
  private let primaryColor = Color.teal

  private var clinicTimeZone: TimeZone {
    TimeZone(identifier: clinicTimezone) ?? .current
  }

  private var weekdayText: String {
    let formatter = DateFormatter()
    formatter.calendar = Calendar(identifier: .gregorian)
    formatter.timeZone = clinicTimeZone
    formatter.dateFormat = "EEEE"
    return formatter.string(from: date)
  }

  private var dateText: String {
    let formatter = DateFormatter()
    formatter.calendar = Calendar(identifier: .gregorian)
    formatter.timeZone = clinicTimeZone
    formatter.dateFormat = "MMMM d"
    return formatter.string(from: date)
  }

  private var timezoneAbbreviation: String? {
    clinicTimeZone.localizedName(for: .shortDaylightSaving, locale: .current)
      ?? clinicTimeZone.localizedName(for: .shortStandard, locale: .current)
      ?? clinicTimeZone.abbreviation()
  }
  
  var body: some View {
    VStack(spacing: 20) {
      Text("Appointment Details")
        .font(.headline)
        .foregroundColor(.secondary)
      
      VStack(spacing: 12) {
        Text(weekdayText)
          .font(.title3)
          .foregroundColor(.secondary)
        
        Text(dateText)
          .font(.system(size: 34, weight: .bold))
        
        Text(timeSlot.displayTime)
          .font(.title2)
          .foregroundColor(primaryColor)
          .padding(.vertical, 8)
          .padding(.horizontal, 16)
          .background(primaryColor.opacity(0.1))
          .cornerRadius(12)

        if let abbreviation = timezoneAbbreviation {
          Text("Clinic time: \(abbreviation)")
            .font(.footnote)
            .foregroundColor(.secondary)
        }
      }
    }
    .frame(maxWidth: .infinity)
    .padding(24)
    .background(
      RoundedRectangle(cornerRadius: 20)
        .fill(.ultraThinMaterial)
    )
    .overlay(
      RoundedRectangle(cornerRadius: 20)
        .stroke(primaryColor.opacity(0.2), lineWidth: 1)
    )
  }
}
