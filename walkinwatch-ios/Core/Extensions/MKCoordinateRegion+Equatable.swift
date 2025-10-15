//
//  MKCoordinateRegion+Equatable.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-27.
//

import MapKit

extension MKCoordinateRegion: @retroactive Equatable {
  public static func == (lhs: MKCoordinateRegion, rhs: MKCoordinateRegion) -> Bool {
    return lhs.center.latitude == rhs.center.latitude &&
    lhs.center.longitude == rhs.center.longitude &&
    lhs.span.latitudeDelta == rhs.span.latitudeDelta &&
    lhs.span.longitudeDelta == rhs.span.longitudeDelta
  }
} 
