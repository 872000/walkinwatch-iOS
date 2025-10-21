//
//  ChatbotService.swift
//  walkinwatch-ios
//
//  Created by Eli Munoz on 2025-10-09.
//import Foundation
//
//enum ChatbotError: Error {
//    case invalidURL
//    case networkError(Error)
//    case invalidResponse
//    case authenticationRequired
//    case backendError(String)
//}
//
//class ChatbotService {
//    static let shared = ChatbotService()
//    private let baseURL = Config.REST.baseURL
//
//    // Custom session with longer timeout
//    private let longTimeoutSession: URLSession = {
//        let config = URLSessionConfiguration.default
//        config.timeoutIntervalForRequest = 300 // 5 minutes
//        config.timeoutIntervalForResource = 300
//        return URLSession(configuration: config)
//    }()
//
//    // Creates devtools session and stores token
//    func createDevtoolsSession() async throws {
//        guard let url = URL(string: "\(baseURL)/devtools/session") else {
//            throw ChatbotError.invalidURL
//        }
//
//        var request = URLRequest(url: url)
//        request.httpMethod = "POST"
//        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
//
//        print("[Session] → POST \(url.absoluteString)")
//
//        do {
//            let (data, response) = try await longTimeoutSession.data(for: request)
//            guard let httpResponse = response as? HTTPURLResponse else {
//                throw ChatbotError.invalidResponse
//            }
//
//            print("[Session] ← Status: \(httpResponse.statusCode)")
//            print("[Session] ← Body: \(String(data: data, encoding: .utf8) ?? "<empty>")")
//
//            if httpResponse.statusCode != 201 {
//                throw ChatbotError.backendError("Failed to create session")
//            }
//
//            let session = try JSONDecoder().decode(SessionResponse.self, from: data)
//            AuthViewModel.shared.token = session.data.token
//            print("[Session] ✅ Token saved: \(session.data.token)")
//        } catch {
//            print("[Session] ❌ Error:", error)
//            throw ChatbotError.networkError(error)
//        }
//    }
//
//    // Send message with optional progressive streaming
//    func sendMessage(
//        message: String,
//        option: ChatOption,
//        onChunk: ((String) -> Void)? = nil  // optional streaming closure
//    ) async throws -> String {
//
//        // Ensure session and token
//        if AuthViewModel.shared.token == nil {
//            try await createDevtoolsSession()
//        }
//        guard let token = AuthViewModel.shared.token else {
//            throw ChatbotError.authenticationRequired
//        }
//
//        guard let url = URL(string: "\(baseURL)/llm/chat") else {
//            throw ChatbotError.invalidURL
//        }
//
//        var request = URLRequest(url: url)
//        request.httpMethod = "POST"
//        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
//        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
//
//        let body: [String: Any] = [
//            "provider": "local",
//            "stream": true,
//            "messages": [
//                ["role": "user", "content": message.isEmpty ? "Hello" : message]
//            ],
//            "profile": option.profile,
//            "responseType": "text"
//        ]
//        request.httpBody = try JSONSerialization.data(withJSONObject: body)
//
//        print("[LLM] → POST \(url.absoluteString)")
//        print("[LLM] → Body: \(String(data: request.httpBody!, encoding: .utf8) ?? "<empty>")")
//
//        // Streaming request
//        func streamRequest() async throws -> String {
//            let (stream, response) = try await longTimeoutSession.bytes(for: request)
//
//            guard let httpResponse = response as? HTTPURLResponse else {
//                throw ChatbotError.invalidResponse
//            }
//
//            print("[LLM] ← Status: \(httpResponse.statusCode)")
//
//            // Refresh token if 401
//            if httpResponse.statusCode == 401 {
//                print("[LLM] ⚠️ Token expired → refreshing session")
//                try await createDevtoolsSession()
//                return try await sendMessage(message: message, option: option, onChunk: onChunk)
//            }
//
//            if httpResponse.statusCode != 200 {
//                throw ChatbotError.backendError("Server returned \(httpResponse.statusCode)")
//            }
//
//            var fullText = ""
//            for try await line in stream.lines {
//                guard line.starts(with: "data: ") else { continue }
//                let jsonString = line.dropFirst("data: ".count)
//                guard let jsonData = jsonString.data(using: .utf8),
//                      let chunk = try? JSONDecoder().decode(LLMChunk.self, from: jsonData) else { continue }
//
//                switch chunk.type {
//                case "content":
//                    fullText += chunk.data
//                    if let onChunk = onChunk {
//                        DispatchQueue.main.async { onChunk(chunk.data) }
//                    }
//                case "end":
//                    return fullText
//                case "error":
//                    throw ChatbotError.backendError(chunk.data)
//                default:
//                    break
//                }
//            }
//
//            return fullText
//        }
//
//        return try await streamRequest()
//    }
//}
//
//// Profile resolver
//struct PromptProfileResolver {
//    static func resolve(_ name: String) -> String {
//        let validProfiles = [
//            "default", "chatbot_booking", "chatbot_cancel",
//            "chatbot_faq", "chatbot_info", "code_assist", "strict_json"
//        ]
//        return validProfiles.contains(name) ? name : "default"
//    }
//}

import Foundation

enum ChatbotError: Error {
    case invalidURL
    case networkError(Error)
    case invalidResponse
    case authenticationRequired
    case backendError(String)
}

class ChatbotService {
    static let shared = ChatbotService()
    private let baseURL = Config.REST.baseURL

    // Custom session with longer timeout
    private let longTimeoutSession: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 300
        config.timeoutIntervalForResource = 300
        return URLSession(configuration: config)
    }()

    // FAQ content for chatbot_faq
    private let faqContent = """
1. WalkInWatch is a mobile app that helps patients in Canada find nearby walk-in clinics.
2. The app shows wait times and allows booking appointments.
3. Anyone seeking non-emergency care can use it.
4. Clinics benefit by monitoring patient flow and using analytics.
5. The app is secure using cloud infrastructure.
"""

    func createDevtoolsSession() async throws {
        guard let url = URL(string: "\(baseURL)/devtools/session") else {
            throw ChatbotError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        print("[Session] → POST \(url.absoluteString)")

        do {
            let (data, response) = try await longTimeoutSession.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else {
                throw ChatbotError.invalidResponse
            }

            print("[Session] ← Status: \(httpResponse.statusCode)")
            print("[Session] ← Body: \(String(data: data, encoding: .utf8) ?? "<empty>")")

            if httpResponse.statusCode != 201 {
                throw ChatbotError.backendError("Failed to create session")
            }

            let session = try JSONDecoder().decode(SessionResponse.self, from: data)
            AuthViewModel.shared.token = session.data.token
            print("[Session] ✅ Token saved: \(session.data.token)")
        } catch {
            print("[Session] ❌ Error:", error)
            throw ChatbotError.networkError(error)
        }
    }

    func sendMessage(
        message: String,
        option: ChatOption,
        onChunk: ((String) -> Void)? = nil
    ) async throws -> String {

        if AuthViewModel.shared.token == nil {
            try await createDevtoolsSession()
        }
        guard let token = AuthViewModel.shared.token else {
            throw ChatbotError.authenticationRequired
        }

        guard let url = URL(string: "\(baseURL)/llm/chat") else {
            throw ChatbotError.invalidURL
        }

        var messages: [[String: String]] = []

        // Inject FAQ content if profile is chatbot_faq
        if option.profile == "chatbot_faq" {
            messages = [
                ["role": "system", "content": "You are the WalkInWatch FAQ assistant. Answer concisely based on provided FAQ context."],
                ["role": "user", "content": faqContent],
                ["role": "user", "content": message.isEmpty ? "Hello" : message]
            ]
        } else {
            messages = [
                ["role": "user", "content": message.isEmpty ? "Hello" : message]
            ]
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        let body: [String: Any] = [
            "provider": "local",
            "stream": true,
            "messages": messages,
            "profile": option.profile,
            "responseType": "text"
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        print("[LLM] → POST \(url.absoluteString)")
        print("[LLM] → Body: \(String(data: request.httpBody!, encoding: .utf8) ?? "<empty>")")

        func streamRequest() async throws -> String {
            let (stream, response) = try await longTimeoutSession.bytes(for: request)
            guard let httpResponse = response as? HTTPURLResponse else {
                throw ChatbotError.invalidResponse
            }

            print("[LLM] ← Status: \(httpResponse.statusCode)")

            if httpResponse.statusCode == 401 {
                print("[LLM] ⚠️ Token expired → refreshing session")
                try await createDevtoolsSession()
                return try await sendMessage(message: message, option: option, onChunk: onChunk)
            }

            if httpResponse.statusCode != 200 {
                throw ChatbotError.backendError("Server returned \(httpResponse.statusCode)")
            }

            var fullText = ""
            for try await line in stream.lines {
                guard line.starts(with: "data: ") else { continue }
                let jsonString = line.dropFirst("data: ".count)
                guard let jsonData = jsonString.data(using: .utf8),
                      let chunk = try? JSONDecoder().decode(LLMChunk.self, from: jsonData) else { continue }

                switch chunk.type {
                case "content":
                    fullText += chunk.data
                    if let onChunk = onChunk {
                        DispatchQueue.main.async { onChunk(chunk.data) }
                    }
                case "end":
                    return fullText
                case "error":
                    throw ChatbotError.backendError(chunk.data)
                default:
                    break
                }
            }

            return fullText
        }

        return try await streamRequest()
    }
}

// Profile resolver
struct PromptProfileResolver {
    static func resolve(_ name: String) -> String {
        let validProfiles = [
            "default", "chatbot_booking", "chatbot_cancel",
            "chatbot_faq", "chatbot_info", "code_assist", "strict_json"
        ]
        return validProfiles.contains(name) ? name : "default"
    }
}
