//
//  ChatbotModels.swift
//  walkinwatch-ios
//
//  Created by Eli Munoz on 2025-10-08.

import Foundation
import SwiftUI

enum ChatRole: String, Codable {
    case user
    case assistant
    case system
}

struct ChatMessage: Identifiable, Equatable {
    let id = UUID()
    var text: String
    let role: ChatRole
    var isTypingIndicator: Bool = false

    static func == (lhs: ChatMessage, rhs: ChatMessage) -> Bool {
        return lhs.id == rhs.id &&
               lhs.text == rhs.text &&
               lhs.role == rhs.role &&
               lhs.isTypingIndicator == rhs.isTypingIndicator
    }
}

struct ChatOption: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let profile: String
    let requiresClinic: Bool
    var date: Date? = nil

    static func == (lhs: ChatOption, rhs: ChatOption) -> Bool {
        return lhs.id == rhs.id &&
               lhs.title == rhs.title &&
               lhs.profile == rhs.profile &&
               lhs.requiresClinic == rhs.requiresClinic
    }
}

struct LLMChatMessage: Codable {
    let role: ChatRole
    let content: String
}

struct ChatRequest: Codable {
    let messages: [LLMChatMessage]
    let profile: String
    let responseType: String
}

struct ChatResponse: Codable {
    let status: String
    let data: ChatData

    struct ChatData: Codable {
        let content: String
        let finishReason: String?
        let usage: Usage?

        struct Usage: Codable {
            let provider: String?
            let model: String?
        }
    }
}

struct SessionResponse: Codable {
    struct DataContent: Codable {
        let token: String
    }
    let status: String
    let data: DataContent
}

//LLMChunk model for decoding SSE chunks
struct LLMChunk: Codable {
    let type: String
    let data: String
    let index: Int?
}
