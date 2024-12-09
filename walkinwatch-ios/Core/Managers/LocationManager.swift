//
//  MKCoordinateRegion+Equatable.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-27.
//

import CoreLocation

enum LocationError: Error {
  case authorizationDenied
  case locationDisabled
  case updateFailed(Error)
}

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
  let manager = CLLocationManager()
  @Published var location: CLLocation?
  @Published var error: LocationError?
  
  override init() {
    super.init()
    manager.delegate = self
    manager.desiredAccuracy = kCLLocationAccuracyBest
  }
  
  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    switch manager.authorizationStatus {
    case .denied, .restricted:
      error = .authorizationDenied
    case .notDetermined:
      manager.requestWhenInUseAuthorization()
    case .authorizedWhenInUse, .authorizedAlways:
      manager.requestLocation()
    @unknown default:
      break
    }
  }
  
  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    location = locations.first
  }
  
  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    if (error as? CLError)?.code == .locationUnknown {
      return
    }
    self.error = .updateFailed(error)
  }
}
