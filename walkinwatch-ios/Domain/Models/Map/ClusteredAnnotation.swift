//
//  ClusteredAnnotation.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-27.
//

import MapKit

struct ClusteredAnnotation: Identifiable {
  let id = UUID()
  let coordinate: CLLocationCoordinate2D
  let clinics: [Clinic]
}
