//
//  ChatbotModels.swift
//  walkinwatch-ios
//
//  Created by Eli Munoz on 2025-10-08.
//

import Foundation

enum ChatRole {
    case user
    case bot
}

struct ChatMessage: Identifiable {
    let id: UUID
    let text: String
    let role: ChatRole
}

struct ChatOption: Identifiable {
    let id = UUID()
    let title: String
    let responsePreview: String
}

