import MapKit

struct ClusteredAnnotation: Identifiable {
  let id = UUID()
  let coordinate: CLLocationCoordinate2D
  let clinics: [Clinic]
}
