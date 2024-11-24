import CoreLocation

enum LocationError: Error {
  case authorizationDenied
  case locationDisabled
  case updateFailed(Error)
}

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
  private let manager = CLLocationManager()
  @Published var location: CLLocation?
  @Published var error: LocationError?
  
  override init() {
    super.init()
    manager.delegate = self
    manager.desiredAccuracy = kCLLocationAccuracyBest
    manager.startUpdatingLocation()
  }
  
  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    switch manager.authorizationStatus {
    case .denied, .restricted:
      error = .authorizationDenied
    case .notDetermined:
      manager.requestWhenInUseAuthorization()
    default:
      break
    }
  }
  
  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    location = locations.first
  }
  
  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    self.error = .updateFailed(error)
  }
}
