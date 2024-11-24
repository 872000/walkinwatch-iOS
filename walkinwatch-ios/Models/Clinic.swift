import CoreLocation

struct Clinic: Identifiable {
  let id = UUID()
  let name: String
  let waitTime: String
  let distance: String
  let coordinate: CLLocationCoordinate2D
}

