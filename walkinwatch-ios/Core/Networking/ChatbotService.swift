//
//  ChatbotService.swift
//  walkinwatch-ios
//
//  Created by Eli Munoz on 2025-10-09.

import Foundation

//ToDo: Implement some other LLM to have better control of what the LLM gives out. It is too slow for local.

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
    private var anonymousToken: String?

    // Custom session with longer timeout. Needed to ensure LLM has enough time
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

    private func createDevtoolsSession() async throws -> String {
        guard let url = URL(string: "\(baseURL)/devtools/session") else {
            throw ChatbotError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

//        print("[Session] → POST \(url.absoluteString)")

        do {
            let (data, response): (Data, URLResponse)

            do {
                (data, response) = try await longTimeoutSession.data(for: request)
            } catch {
                throw ChatbotError.networkError(error)
            }

            guard let httpResponse = response as? HTTPURLResponse else {
                throw ChatbotError.invalidResponse
            }

//            print("[Session] ← Status: \(httpResponse.statusCode)")
//            print("[Session] ← Body: \(String(data: data, encoding: .utf8) ?? "<empty>")")

            if httpResponse.statusCode != 201 {
                throw ChatbotError.backendError("Failed to create session")
            }

            let session = try JSONDecoder().decode(SessionResponse.self, from: data)
            return session.data.token
        } catch {
//            print("[Session] ❌ Error:", error)
            throw ChatbotError.networkError(error)
        }
    }

    func sendMessage(
        message: String,
        option: ChatOption,
        onChunk: ((String) -> Void)? = nil
    ) async throws -> String {

        let profileName = PromptProfileResolver.resolve(option.profile)

        guard let url = URL(string: "\(baseURL)/llm/chat") else {
            throw ChatbotError.invalidURL
        }

        var messages: [[String: String]] = []

        // Inject FAQ content if profile is chatbot_faq
        if profileName == "chatbot_faq" {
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

        let body: [String: Any] = [
            "provider": "local",
            "stream": true,
            "messages": messages,
            "profile": profileName,
            "responseType": "text"
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        func makeRequest(with token: String) -> URLRequest {
            var signedRequest = request
            signedRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            return signedRequest
        }

        func stream(using tokenInfo: (token: String, isAnonymous: Bool), allowRetry: Bool = true) async throws -> String {
            let signedRequest = makeRequest(with: tokenInfo.token)

            let streamBytes: URLSession.AsyncBytes
            let response: URLResponse

            do {
                (streamBytes, response) = try await longTimeoutSession.bytes(for: signedRequest)
            } catch {
                throw ChatbotError.networkError(error)
            }

            guard let httpResponse = response as? HTTPURLResponse else {
                throw ChatbotError.invalidResponse
            }

            if httpResponse.statusCode == 401 {
                if tokenInfo.isAnonymous {
                    await clearAnonymousToken()
                    if allowRetry {
                        let refreshed = try await ensureToken()
                        return try await stream(using: refreshed, allowRetry: false)
                    }
                } else if allowRetry, await AuthViewModel.shared.refreshSession() {
                    let refreshed = try await ensureToken()
                    return try await stream(using: refreshed, allowRetry: false)
                }
                throw ChatbotError.authenticationRequired
            }

            if httpResponse.statusCode != 200 {
                throw ChatbotError.backendError("Server returned \(httpResponse.statusCode)")
            }

            var fullText = ""
            for try await line in streamBytes.lines {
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

        let tokenInfo = try await ensureToken()
        return try await stream(using: tokenInfo)
    }

    private func ensureToken() async throws -> (token: String, isAnonymous: Bool) {
        if let userToken = await currentUserToken() {
            return (userToken, false)
        }

        if let cachedToken = await currentAnonymousToken() {
            return (cachedToken, true)
        }

        let newToken = try await createDevtoolsSession()
        await storeAnonymousToken(newToken)
        return (newToken, true)
    }

    private func clearAnonymousToken() async {
        await storeAnonymousToken(nil)
    }

    @MainActor
    private func currentUserToken() -> String? {
        AuthViewModel.shared.token
    }

    @MainActor
    private func currentAnonymousToken() -> String? {
        anonymousToken
    }

    @MainActor
    private func storeAnonymousToken(_ token: String?) {
        anonymousToken = token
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
