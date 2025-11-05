//
//  ClinicRow.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-27.
//

import CoreLocation

struct Clinic: Identifiable, Equatable {
  let id: String
  let name: String
  let waitTime: String
  let distance: String
  let timezone: String
  let coordinate: CLLocationCoordinate2D
  let rating: Double
  let numberOfRatings: Int
  let imageURL: String?
  let address: String
  let isOpen: Bool
  let services: [String]
  let phoneNumber: String
  let availableTimeSlots: [AvailableTimeSlot]?
  let bookingHorizonDays: Int?
  
  static func == (lhs: Clinic, rhs: Clinic) -> Bool {
    guard lhs.id == rhs.id,
          lhs.name == rhs.name,
          lhs.waitTime == rhs.waitTime,
          lhs.distance == rhs.distance,
          lhs.timezone == rhs.timezone,
          lhs.coordinate.latitude == rhs.coordinate.latitude,
          lhs.coordinate.longitude == rhs.coordinate.longitude,
          lhs.rating == rhs.rating,
          lhs.numberOfRatings == rhs.numberOfRatings,
          lhs.imageURL == rhs.imageURL,
          lhs.address == rhs.address,
          lhs.isOpen == rhs.isOpen,
          lhs.services == rhs.services,
          lhs.phoneNumber == rhs.phoneNumber,
          lhs.bookingHorizonDays == rhs.bookingHorizonDays else {
      return false
    }

    switch (lhs.availableTimeSlots, rhs.availableTimeSlots) {
    case (nil, nil):
      return true
    case let (leftSlots?, rightSlots?):
      return leftSlots == rightSlots
    default:
      return false
    }
  }
}

struct AvailableTimeSlot: Codable, Identifiable, Equatable {
  let id: UUID
  let date: Date
  let time: String
  let isAvailable: Bool
  
  init(date: Date, time: String, isAvailable: Bool = true) {
    self.id = UUID()
    self.date = date
    self.time = time
    self.isAvailable = isAvailable
  }
  
  static func == (lhs: AvailableTimeSlot, rhs: AvailableTimeSlot) -> Bool {
    lhs.date == rhs.date &&
    lhs.time == rhs.time &&
    lhs.isAvailable == rhs.isAvailable
  }
}
