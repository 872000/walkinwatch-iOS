//
//  AppointmentService.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-08.
//

import Foundation

enum AppointmentError: Error {
  case invalidURL
  case networkError(Error)
  case invalidResponse
  case bookingFailed(String)
  case cancellationFailed(String)
  case authenticationRequired
  case checkInFailed(String)
  case startServiceFailed(String)
}

class AppointmentService {
  static let shared = AppointmentService()
  private let baseURL = Config.REST.baseURL
  
  private func currentToken() async -> String? {
    await MainActor.run {
      AuthViewModel.shared.token
    }
  }
  
  private func resolveClinicId(_ rawClinicId: String?) -> String {
    let trimmed = rawClinicId?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    if trimmed.isEmpty || trimmed == Config.REST.defaultClinicId {
      return Config.REST.defaultClinicId
    }
    
    let hasOnlyDigits = trimmed.rangeOfCharacter(from: CharacterSet.decimalDigits.inverted) == nil
    if hasOnlyDigits {
      // Temporary bridge: backend currently expects the default clinic identifier.
      return Config.REST.defaultClinicId
    }
    
    return trimmed
  }
  
  func bookAppointment(clinicId: String, startTime: Date) async throws -> Bool {
    guard let url = URL(string: "\(baseURL)/appointments") else {
      throw AppointmentError.invalidURL
    }
    
    guard let token = await currentToken() else {
      throw AppointmentError.authenticationRequired
    }

    let clinicIdentifier = resolveClinicId(clinicId)

    let isoFormatter = ISO8601DateFormatter()
    isoFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    let body: [String: Any] = [
      "clinicId": clinicIdentifier,
      "startTime": isoFormatter.string(from: startTime)
    ]
    
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
    request.httpBody = try JSONSerialization.data(withJSONObject: body)
    
    let (data, response) = try await URLSession.shared.data(for: request)
    
    guard let httpResponse = response as? HTTPURLResponse else {
      throw AppointmentError.invalidResponse
    }
    
    switch httpResponse.statusCode {
    case 200, 201:
      return true
    case 401:
      throw AppointmentError.authenticationRequired
    default:
      let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data)
      throw AppointmentError.bookingFailed(errorResponse?.message ?? "Unknown error")
    }
  }
  
  func fetchAppointments(clinicId: String? = nil) async throws -> [Appointment] {
    guard var components = URLComponents(string: "\(baseURL)/appointments") else {
      throw AppointmentError.invalidURL
    }
    
    let resolvedClinicId = resolveClinicId(clinicId)
    components.queryItems = [URLQueryItem(name: "clinicId", value: resolvedClinicId)]
    
    guard let url = components.url else {
      throw AppointmentError.invalidURL
    }
    
    guard let token = await currentToken() else {
      throw AppointmentError.authenticationRequired
    }
    
    var request = URLRequest(url: url)
    request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
    
    let (data, response) = try await URLSession.shared.data(for: request)
    
    guard let httpResponse = response as? HTTPURLResponse else {
      throw AppointmentError.invalidResponse
    }
    
    switch httpResponse.statusCode {
    case 200:
      let decoder = JSONDecoder()
      decoder.dateDecodingStrategy = createDateDecodingStrategy()
      return try decoder.decode(AppointmentResponse.self, from: data).data
      
    case 401:
      throw AppointmentError.authenticationRequired
    default:
      throw AppointmentError.bookingFailed("Failed to fetch appointments")
    }
  }
  
  func cancelAppointment(appointmentId: String) async throws -> Bool {
    guard let url = URL(string: "\(baseURL)/appointments/\(appointmentId)/cancel") else {
      throw AppointmentError.invalidURL
    }
    
    guard let token = await currentToken() else {
      throw AppointmentError.authenticationRequired
    }
    
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
    
    let (data, response) = try await URLSession.shared.data(for: request)
    
    guard let httpResponse = response as? HTTPURLResponse else {
      throw AppointmentError.invalidResponse
    }
    
    switch httpResponse.statusCode {
    case 200:
      let decoder = JSONDecoder()
      decoder.dateDecodingStrategy = createDateDecodingStrategy()
      let response = try? decoder.decode(APIResponse<Appointment>.self, from: data)
      return response?.data != nil
    case 401:
      throw AppointmentError.authenticationRequired
    case 403:
      let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data)
      throw AppointmentError.cancellationFailed(errorResponse?.message ?? "You don't have permission to cancel this appointment")
    case 404:
      let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data)
      throw AppointmentError.cancellationFailed(errorResponse?.message ?? "Appointment not found")
    default:
      let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data)
      throw AppointmentError.cancellationFailed(errorResponse?.message ?? "Failed to cancel appointment")
    }
  }
  
  func checkIn(appointmentId: String) async throws -> Bool {
    guard let url = URL(string: "\(baseURL)/appointments/\(appointmentId)/check-in") else {
      throw AppointmentError.invalidURL
    }
    
    guard let token = await currentToken() else {
      throw AppointmentError.authenticationRequired
    }
    
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
    
    let (data, response) = try await URLSession.shared.data(for: request)
    
    guard let httpResponse = response as? HTTPURLResponse else {
      throw AppointmentError.invalidResponse
    }
    
    switch httpResponse.statusCode {
    case 200:
      return true
    case 401:
      throw AppointmentError.authenticationRequired
    case 404:
      throw AppointmentError.checkInFailed("Appointment not found")
    default:
      let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data)
      throw AppointmentError.checkInFailed(errorResponse?.message ?? "Failed to check in")
    }
  }
  
  func startService(appointmentId: String) async throws -> Bool {
    guard let url = URL(string: "\(baseURL)/appointments/\(appointmentId)/start-service") else {
      throw AppointmentError.invalidURL
    }
    
    guard let token = await currentToken() else {
      throw AppointmentError.authenticationRequired
    }
    
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
    
    let (data, response) = try await URLSession.shared.data(for: request)
    
    guard let httpResponse = response as? HTTPURLResponse else {
      throw AppointmentError.invalidResponse
    }
    
    switch httpResponse.statusCode {
    case 200:
      return true
    case 401:
      throw AppointmentError.authenticationRequired
    case 404:
      throw AppointmentError.startServiceFailed("Appointment not found")
    default:
      let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data)
      throw AppointmentError.startServiceFailed(errorResponse?.message ?? "Failed to start service")
    }
  }
  
  private func createDateDecodingStrategy() -> JSONDecoder.DateDecodingStrategy {
    return .custom { decoder in
      let container = try decoder.singleValueContainer()
      let dateString = try container.decode(String.self)
      
      let dateFormatter = DateFormatter()
      dateFormatter.timeZone = TimeZone(abbreviation: "UTC")
      
      let formats = [
        "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'",
        "yyyy-MM-dd'T'HH:mm:ss'Z'",
        "yyyy-MM-dd'T'HH:mm:ssZ"
      ]
      
      for format in formats {
        dateFormatter.dateFormat = format
        if let date = dateFormatter.date(from: dateString) {
          return date
        }
      }
      
      throw DecodingError.dataCorruptedError(
        in: container,
        debugDescription: "Cannot decode date string \(dateString)"
      )
    }
  }
}
