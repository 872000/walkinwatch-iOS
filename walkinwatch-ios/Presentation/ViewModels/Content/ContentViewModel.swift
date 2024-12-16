//
//  ContentViewModel.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-23.
//

import Foundation
import MapKit

class ContentViewModel: ObservableObject {
  @Published var clinics: [Clinic] = []
  @Published var filteredClinics: [Clinic] = []
  @Published var mapRegion: MKCoordinateRegion?
  
  private var waitTimeFilter: WaitTimeFilter = .all
  private var distanceFilter: DistanceFilter = .all
  private var currentSortOption: SortOption = .waitTime
  private let locationManager: LocationManager
  
  private let clusteringThreshold: Double = 0.00015
  public var currentZoomLevel: Double = 0.01
  
  init(locationManager: LocationManager) {
    self.locationManager = locationManager
    
    WebSocketManager.shared.clinicsUpdateHandler = { [weak self] newClinics in
      DispatchQueue.main.async {
        self?.clinics = newClinics
        self?.filteredClinics = newClinics
        self?.applyFilters(waitTime: self?.waitTimeFilter ?? .all,
                           distance: self?.distanceFilter ?? .all)
      }
    }
  }
  
  func applyFilters(waitTime: WaitTimeFilter, distance: DistanceFilter) {
    self.waitTimeFilter = waitTime
    self.distanceFilter = distance
    
    if let userLocation = locationManager.location?.coordinate {
      let distanceInKm: Double = {
        switch distance {
        case .lessThan5: return 5
        case .lessThan10: return 10
        case .lessThan20: return 20
        case .all: return 20
        }
      }()
      
      let span = MKCoordinateSpan(
        latitudeDelta: distanceInKm / 111.0,
        longitudeDelta: distanceInKm / 111.0
      )
      
      let screenHeight = UIScreen.main.bounds.height
      let panelHeight: CGFloat = 300
      let visibleMapHeight = screenHeight - panelHeight
      let proportion = visibleMapHeight / screenHeight
      
      let latitudeShift = span.latitudeDelta * -(0.6 - proportion / 2)
      
      let adjustedCenter = CLLocationCoordinate2D(
        latitude: userLocation.latitude + latitudeShift,
        longitude: userLocation.longitude
      )
      
      mapRegion = MKCoordinateRegion(
        center: adjustedCenter,
        span: span
      )
    }
    
    filteredClinics = clinics.filter { clinic in
      let passesWaitTime = filterByWaitTime(clinic)
      let passesDistance = filterByDistance(clinic)
      return passesWaitTime && passesDistance
    }
    
    applySorting(by: currentSortOption)
  }
  
  func applySorting(by option: SortOption) {
    currentSortOption = option
    filteredClinics.sort { clinic1, clinic2 in
      switch option {
      case .waitTime:
        return extractWaitMinutes(from: clinic1.waitTime) < extractWaitMinutes(from: clinic2.waitTime)
      case .distance:
        return extractDistance(from: clinic1.distance) < extractDistance(from: clinic2.distance)
      case .name:
        return clinic1.name < clinic2.name
      }
    }
  }
  
  private func filterByWaitTime(_ clinic: Clinic) -> Bool {
    guard waitTimeFilter != .all else { return true }
    
    let waitMinutes = extractWaitMinutes(from: clinic.waitTime)
    switch waitTimeFilter {
    case .lessThan30:
      return waitMinutes < 30
    case .lessThan60:
      return waitMinutes < 60
    case .moreThan60:
      return waitMinutes >= 60
    case .all:
      return true
    }
  }
  
  private func filterByDistance(_ clinic: Clinic) -> Bool {
    guard distanceFilter != .all else { return true }
    
    let distanceKm = extractDistance(from: clinic.distance)
    switch distanceFilter {
    case .lessThan5:
      return distanceKm < 5
    case .lessThan10:
      return distanceKm < 10
    case .lessThan20:
      return distanceKm < 20
    case .all:
      return true
    }
  }
  
  private func extractWaitMinutes(from waitTime: String) -> Int {
    let components = waitTime.components(separatedBy: CharacterSet.decimalDigits.inverted)
    let numbers = components.compactMap { Int($0) }
    if waitTime.contains("hour") {
      return (numbers[0] * 60) + (numbers.count > 1 ? numbers[1] : 0)
    }
    return numbers.first ?? 0
  }
  
  private func extractDistance(from distance: String) -> Double {
    let components = distance.components(separatedBy: " ")
    return Double(components[0]) ?? 0
  }
  
  public func clusterAnnotations(clinics: [Clinic]) -> [ClusteredAnnotation] {
    let threshold = getClusteringThreshold()
    var clusters: [ClusteredAnnotation] = []
    var processedClinics = Set<String>()
    
    for clinic in clinics {
      if processedClinics.contains(clinic.id) { continue }
      
      var clusterClinics = [clinic]
      processedClinics.insert(clinic.id)
      
      for otherClinic in clinics {
        if processedClinics.contains(otherClinic.id) { continue }
        
        let distance = sqrt(
          pow(clinic.coordinate.latitude - otherClinic.coordinate.latitude, 2) +
          pow(clinic.coordinate.longitude - otherClinic.coordinate.longitude, 2)
        )
        
        if distance <= threshold {
          clusterClinics.append(otherClinic)
          processedClinics.insert(otherClinic.id)
        }
      }
      
      let centerCoordinate = calculateClusterCenter(for: clusterClinics)
      clusters.append(ClusteredAnnotation(coordinate: centerCoordinate, clinics: clusterClinics))
    }
    
    return clusters
  }
  
  private func getClusteringThreshold() -> Double {
    let zoomFactor = pow(currentZoomLevel / 0.01, 1.5)
    return clusteringThreshold * zoomFactor
  }
  
  private func calculateClusterCenter(for clinics: [Clinic]) -> CLLocationCoordinate2D {
    let totalLatitude = clinics.reduce(0.0) { $0 + $1.coordinate.latitude }
    let totalLongitude = clinics.reduce(0.0) { $0 + $1.coordinate.longitude }
    let count = Double(clinics.count)
    
    return CLLocationCoordinate2D(
      latitude: totalLatitude / count,
      longitude: totalLongitude / count
    )
  }
}
