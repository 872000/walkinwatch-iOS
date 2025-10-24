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
  private let session: URLSession

  init(session: URLSession = .shared) {
    self.session = session
  }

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

  private func performRequest(_ request: URLRequest) async throws -> (Data, URLResponse) {
    do {
      return try await session.data(for: request)
    } catch {
      throw AppointmentError.networkError(error)
    }
  }

  private func executeAuthorizedRequest(
    retryOnUnauthorized: Bool = true,
    builder: (String) throws -> URLRequest
  ) async throws -> (Data, HTTPURLResponse) {
    guard let token = await currentToken() else {
      throw AppointmentError.authenticationRequired
    }

    let initialRequest: URLRequest
    do {
      initialRequest = try builder(token)
    } catch let error as AppointmentError {
      throw error
    } catch {
      throw AppointmentError.invalidResponse
    }

    let (data, response) = try await performRequest(initialRequest)
    guard let httpResponse = response as? HTTPURLResponse else {
      throw AppointmentError.invalidResponse
    }

    if httpResponse.statusCode == 401 {
      guard retryOnUnauthorized, await AuthViewModel.shared.refreshSession() else {
        throw AppointmentError.authenticationRequired
      }

      guard let refreshedToken = await currentToken() else {
        throw AppointmentError.authenticationRequired
      }

      let retryRequest: URLRequest
      do {
        retryRequest = try builder(refreshedToken)
      } catch let error as AppointmentError {
        throw error
      } catch {
        throw AppointmentError.invalidResponse
      }

      let (retryData, retryResponse) = try await performRequest(retryRequest)
      guard let retryHttpResponse = retryResponse as? HTTPURLResponse else {
        throw AppointmentError.invalidResponse
      }

      if retryHttpResponse.statusCode == 401 {
        throw AppointmentError.authenticationRequired
      }

      return (retryData, retryHttpResponse)
    }

    return (data, httpResponse)
  }

  private func decodeErrorMessage(from data: Data, fallback: String) -> String {
    guard let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data) else {
      return fallback
    }
    return errorResponse.message
  }

  func bookAppointment(clinicId: String, startTime: Date) async throws -> Bool {
    guard let url = URL(string: "\(baseURL)/appointments") else {
      throw AppointmentError.invalidURL
    }

    let clinicIdentifier = resolveClinicId(clinicId)

    let isoFormatter = ISO8601DateFormatter()
    isoFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    let body: [String: Any] = [
      "clinicId": clinicIdentifier,
      "startTime": isoFormatter.string(from: startTime),
    ]

    let (data, response) = try await executeAuthorizedRequest { token in
      var request = URLRequest(url: url)
      request.httpMethod = "POST"
      request.setValue("application/json", forHTTPHeaderField: "Content-Type")
      request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
      do {
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
      } catch {
        throw AppointmentError.bookingFailed("Failed to encode appointment request.")
      }
      return request
    }

    switch response.statusCode {
    case 200, 201:
      return true
    case 400, 409:
      let message = decodeErrorMessage(
        from: data,
        fallback: "This appointment slot is no longer available."
      )
      throw AppointmentError.bookingFailed(message)
    default:
      let message = decodeErrorMessage(
        from: data,
        fallback: "We couldn't complete your booking. Please try again."
      )
      throw AppointmentError.bookingFailed(message)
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

    let (data, response) = try await executeAuthorizedRequest { token in
      var request = URLRequest(url: url)
      request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
      return request
    }

    switch response.statusCode {
    case 200:
      let decoder = JSONDecoder()
      decoder.dateDecodingStrategy = createDateDecodingStrategy()
      return try decoder.decode(AppointmentResponse.self, from: data).data
    default:
      let message = decodeErrorMessage(
        from: data,
        fallback: "We couldn't load your appointments right now."
      )
      throw AppointmentError.bookingFailed(message)
    }
  }

  func cancelAppointment(appointmentId: String) async throws -> Bool {
    guard let url = URL(string: "\(baseURL)/appointments/\(appointmentId)/cancel") else {
      throw AppointmentError.invalidURL
    }

    let (data, response) = try await executeAuthorizedRequest { token in
      var request = URLRequest(url: url)
      request.httpMethod = "POST"
      request.setValue("application/json", forHTTPHeaderField: "Content-Type")
      request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
      return request
    }

    switch response.statusCode {
    case 200:
      let decoder = JSONDecoder()
      decoder.dateDecodingStrategy = createDateDecodingStrategy()
      let apiResponse = try? decoder.decode(APIResponse<Appointment>.self, from: data)
      return apiResponse?.data != nil
    case 403:
      let message = decodeErrorMessage(
        from: data,
        fallback: "You don't have permission to cancel this appointment."
      )
      throw AppointmentError.cancellationFailed(message)
    case 404:
      let message = decodeErrorMessage(
        from: data,
        fallback: "Appointment not found."
      )
      throw AppointmentError.cancellationFailed(message)
    default:
      let message = decodeErrorMessage(
        from: data,
        fallback: "We couldn't cancel the appointment. Please try again."
      )
      throw AppointmentError.cancellationFailed(message)
    }
  }

  func checkIn(appointmentId: String) async throws -> Bool {
    guard let url = URL(string: "\(baseURL)/appointments/\(appointmentId)/check-in") else {
      throw AppointmentError.invalidURL
    }

    let (data, response) = try await executeAuthorizedRequest { token in
      var request = URLRequest(url: url)
      request.httpMethod = "POST"
      request.setValue("application/json", forHTTPHeaderField: "Content-Type")
      request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
      return request
    }

    switch response.statusCode {
    case 200:
      return true
    case 404:
      throw AppointmentError.checkInFailed("Appointment not found.")
    default:
      let message = decodeErrorMessage(
        from: data,
        fallback: "We couldn't complete the check-in. Please try again."
      )
      throw AppointmentError.checkInFailed(message)
    }
  }

  func startService(appointmentId: String) async throws -> Bool {
    guard let url = URL(string: "\(baseURL)/appointments/\(appointmentId)/start-service") else {
      throw AppointmentError.invalidURL
    }

    let (data, response) = try await executeAuthorizedRequest { token in
      var request = URLRequest(url: url)
      request.httpMethod = "POST"
      request.setValue("application/json", forHTTPHeaderField: "Content-Type")
      request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
      return request
    }

    switch response.statusCode {
    case 200:
      return true
    case 404:
      throw AppointmentError.startServiceFailed("Appointment not found.")
    default:
      let message = decodeErrorMessage(
        from: data,
        fallback: "We couldn't start the appointment service. Please try again."
      )
      throw AppointmentError.startServiceFailed(message)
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
        "yyyy-MM-dd'T'HH:mm:ssZ",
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

extension AppointmentError: LocalizedError {
  var errorDescription: String? {
    switch self {
    case .invalidURL:
      return "We couldn't prepare the appointments request. Please try again."
    case .networkError:
      return "We couldn't reach the server. Check your connection and try again."
    case .invalidResponse:
      return "The appointments service returned an unexpected response."
    case .bookingFailed(let message),
         .cancellationFailed(let message),
         .checkInFailed(let message),
         .startServiceFailed(let message):
      return message
    case .authenticationRequired:
      return "Your session expired. Please sign in again."
    }
  }
}
