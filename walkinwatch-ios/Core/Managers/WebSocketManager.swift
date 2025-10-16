//
//  WebSocketManager.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-25.
//

import Foundation
import CoreLocation

class WebSocketManager: WebSocketClientDelegate {
  static let shared = WebSocketManager()
  private(set) var webSocket: WebSocketClient?
  var clinicsUpdateHandler: (([Clinic]) -> Void)?
  var currentLocation: CLLocationCoordinate2D?
  var connectionStateHandler: ((Bool) -> Void)?
  private let fallbackCoordinate = CLLocationCoordinate2D(latitude: 43.4689, longitude: -79.6987)
  private var hasRequestedInitialClinics = false
  private var appointmentStatusObserver: NSObjectProtocol?
  
  private init() {
    do {
      NSLog("Initializing WebSocket Manager")
      webSocket = try WebSocketClient(
        host: Config.WebSocket.host,
        port: Config.WebSocket.port,
        path: Config.WebSocket.path
      )
      webSocket?.delegate = self
    } catch {
      NSLog("❌ Failed to initialize WebSocket: \(error)")
    }

    appointmentStatusObserver = NotificationCenter.default.addObserver(
      forName: .appointmentStatusUpdated,
      object: nil,
      queue: .main
    ) { [weak self] _ in
      self?.refreshClinics()
    }
  }

  deinit {
    if let observer = appointmentStatusObserver {
      NotificationCenter.default.removeObserver(observer)
    }
  }
  
  func setInitialLocation(_ location: CLLocationCoordinate2D) {
    currentLocation = location
    if webSocket?.isConnected == true {
      requestClinics(location)
      hasRequestedInitialClinics = true
    } else {
      requestClinicsIfReady()
    }
  }
  
  private func requestClinicsIfReady() {
    if let location = currentLocation, webSocket?.isConnected == true {
      requestClinics(location)
      hasRequestedInitialClinics = true
      return
    }
    
    if webSocket?.isConnected == true && !hasRequestedInitialClinics {
      NSLog("🔍 Requesting clinics using fallback coordinate \(fallbackCoordinate)")
      requestClinics(fallbackCoordinate)
      hasRequestedInitialClinics = true
    }
  }
  
  private func requestClinics(_ coordinate: CLLocationCoordinate2D) {
    NSLog("🔍 Requesting clinics at \(coordinate)")
    let data: [String: Any] = [
      "latitude": coordinate.latitude,
      "longitude": coordinate.longitude,
      "radius": 5000
    ]
    send(event: "clinics_get", data: data)
  }

  func refreshClinics() {
    guard webSocket?.isConnected == true else {
      return
    }

    let coordinate = currentLocation ?? fallbackCoordinate
    NSLog("🔄 Refreshing clinics at \(coordinate)")
    requestClinics(coordinate)
    hasRequestedInitialClinics = true
  }
  
  // MARK: - WebSocketClientDelegate
  
  func webSocketDidConnect() {
    NSLog("✅ WebSocket connected")
    connectionStateHandler?(true)
    requestClinicsIfReady()
  }
  
  func webSocketDidDisconnect(error: Error?) {
    if let error = error {
      NSLog("❌ WebSocket disconnected with error: \(error)")
    } else {
      NSLog("WebSocket disconnected")
    }
    connectionStateHandler?(false)
    hasRequestedInitialClinics = false
  }
  
  func webSocketDidReceiveMessage(_ message: String) {
    NSLog("📨 Received message: \(message)")
    
    guard let data = message.data(using: .utf8),
          let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
          let event = json["event"] as? String else {
      return
    }
    
    switch event {
    case "clinics_update":
      if let data = json["data"] as? [String: Any],
         let result = data["result"] as? [String: Any],
         let success = result["success"] as? Bool,
         success,
         let clinicsData = result["clinics"] as? [[String: Any]] {
        
        let clinics = clinicsData.compactMap { clinicData -> Clinic? in
          guard let id = clinicData["id"] as? String,
                let name = clinicData["name"] as? String,
                let waitTime = clinicData["waitTime"] as? String,
                let distance = clinicData["distance"] as? String,
                let timezone = clinicData["timezone"] as? String,
                let coordinate = clinicData["coordinate"] as? [String: Any],
                let lat = coordinate["latitude"] as? Double,
                let lon = coordinate["longitude"] as? Double else {
            return nil
          }
          let bookingHorizon = clinicData["bookingHorizonDays"] as? NSNumber
          return Clinic(
            id: id,
            name: name,
            waitTime: waitTime,
            distance: distance,
            timezone: timezone,
            coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lon),
            rating: clinicData["rating"] as? Double ?? 0.0,
            numberOfRatings: clinicData["numberOfRatings"] as? Int ?? 0,
            imageURL: clinicData["imageURL"] as? String,
            address: clinicData["address"] as? String ?? "Address not available",
            isOpen: clinicData["isOpen"] as? Bool ?? true,
            services: clinicData["services"] as? [String] ?? [],
            phoneNumber: clinicData["phoneNumber"] as? String ?? "Phone not available",
            availableTimeSlots: parseTimeSlots(clinicData["availableTimeSlots"] as? [[String: Any]]),
            bookingHorizonDays: bookingHorizon?.intValue
          )
        }
        DispatchQueue.main.async {
          self.clinicsUpdateHandler?(clinics)
        }
      }
    default:
      break
    }
  }
  
  func send(event: String, data: [String: Any]) {
    webSocket?.send(event: event, data: data)
  }
  
  private func parseTimeSlots(_ slotsData: [[String: Any]]?) -> [AvailableTimeSlot]? {
    guard let slotsData = slotsData else { return nil }
    
    let formatter = ISO8601DateFormatter()
    formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    
    return slotsData.compactMap { slotData in
      guard let dateString = slotData["date"] as? String,
            let time = slotData["time"] as? String,
            let isAvailable = slotData["isAvailable"] as? Bool,
            let date = formatter.date(from: dateString) else {
        return nil
      }
      
      return AvailableTimeSlot(
        date: date,
        time: time,
        isAvailable: isAvailable
      )
    }
  }
}
