//
//  ChatbotService.swift
//  walkinwatch-ios
//
//  Created by Eli Munoz on 2025-10-09.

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

    //Creates Session
    func createDevtoolsSession() async throws {
        guard let url = URL(string: "\(baseURL)/devtools/session") else {
            throw ChatbotError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        print("[Session] → POST \(url.absoluteString)")

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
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

    //This sends the message request to LLM
    func sendMessage(message: String, option: ChatOption) async throws -> String {
        // Ensure session and valid token
        if AuthViewModel.shared.token == nil {
            try await createDevtoolsSession()
        }

        guard let token = AuthViewModel.shared.token else {
            throw ChatbotError.authenticationRequired
        }

        // prepare request
        
        guard let url = URL(string: "\(baseURL)/llm/chat") else {
            throw ChatbotError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        // Streaming payload
        let body: [String: Any] = [
            "provider": "local",
            "stream": true,
            "messages": [
                ["role": "user", "content": message.isEmpty ? "Hello" : message]
            ],
            "profile": option.profile,
            "responseType": "text"
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        print("[LLM] → POST \(url.absoluteString)")
        print("[LLM] → Body: \(String(data: request.httpBody!, encoding: .utf8) ?? "<empty>")")

        // helper: perform streaming request, because it returns SSE chunks
        func streamRequest() async throws -> String {
            let (stream, response) = try await URLSession.shared.bytes(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw ChatbotError.invalidResponse
            }

            print("[LLM] ← Status: \(httpResponse.statusCode)")

            // Auto-refresh token if 401
            if httpResponse.statusCode == 401 {
                print("[LLM] ⚠️ Token expired → refreshing session")
                try await createDevtoolsSession()
                return try await sendMessage(message: message, option: option)
            }

            if httpResponse.statusCode != 200 {
                throw ChatbotError.backendError("Server returned \(httpResponse.statusCode)")
            }

            // Collect SSE chunks
            var fullText = ""
            for try await line in stream.lines {
                guard line.starts(with: "data: ") else { continue }
                let jsonString = line.dropFirst("data: ".count)
                guard let jsonData = jsonString.data(using: .utf8),
                      let chunk = try? JSONDecoder().decode(LLMChunk.self, from: jsonData) else { continue }

                switch chunk.type {
                case "content":
                    fullText += chunk.data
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

// profile resolver
struct PromptProfileResolver {
    static func resolve(_ name: String) -> String {
        let validProfiles = [
            "default", "chatbot_booking", "chatbot_cancel",
            "chatbot_faq", "chatbot_info", "code_assist", "strict_json"
        ]
        return validProfiles.contains(name) ? name : "default"
    }
}
