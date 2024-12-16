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
  let coordinate: CLLocationCoordinate2D
  let rating: Double
  let numberOfRatings: Int
  let imageURL: String?
  let address: String
  let isOpen: Bool
  let services: [String]
  let phoneNumber: String
  let availableTimeSlots: [AvailableTimeSlot]?
  
  static func == (lhs: Clinic, rhs: Clinic) -> Bool {
    return lhs.id == rhs.id &&
    lhs.name == rhs.name &&
    lhs.waitTime == rhs.waitTime &&
    lhs.distance == rhs.distance &&
    lhs.coordinate.latitude == rhs.coordinate.latitude &&
    lhs.coordinate.longitude == rhs.coordinate.longitude
  }
}

struct AvailableTimeSlot: Codable, Identifiable {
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
}

