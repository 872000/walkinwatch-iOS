//
//  ClinicRow.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-27.
//

import CoreLocation

struct Clinic: Identifiable, Equatable {
  let id: UUID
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
  
  static func == (lhs: Clinic, rhs: Clinic) -> Bool {
    return lhs.id == rhs.id &&
    lhs.name == rhs.name &&
    lhs.waitTime == rhs.waitTime &&
    lhs.distance == rhs.distance &&
    lhs.coordinate.latitude == rhs.coordinate.latitude &&
    lhs.coordinate.longitude == rhs.coordinate.longitude
  }
}

