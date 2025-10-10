//
//  ChatbotViewModel.swift
//  walkinwatch-ios
//
//  Created by Eli Munoz on 2025-10-08.
//
import Foundation
import SwiftUI

@MainActor
class ChatbotViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var inputText: String = ""
    @Published var showOptions: Bool = true
    
    init() {
        messages.append(ChatMessage(id: UUID(), text: "Hi, how can I help you today?", role: .bot))
    }
    
    //When user sends a message (types it in)
    func sendUserMessage() {
        
        guard !inputText.isEmpty else { return }
        
        let userMsg = ChatMessage(id: UUID(), text: inputText, role: .user)
        messages.append(userMsg)
        inputText = ""
        
        // TODO: Integrate LLM or decision logic
        respondToUser(with: userMsg.text)
    }
    
    //When bot responds to user
    func respondToUser(with text: String) {
        // Placeholder response for demo
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.messages.append(ChatMessage(id: UUID(), text: "Received: \(text). (Demo response, no back-end implemented yet.)", role: .bot))
        }
    }
    
    //ToDo: This is an array in the view right now of the different options, separate it perhaps
    func optionSelected(_ option: ChatOption) {
        showOptions = false
        messages.append(ChatMessage(id: UUID(), text: option.title, role: .user))
        
        // Placeholder: Send pre-defined bot response
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.messages.append(ChatMessage(id: UUID(), text: option.responsePreview, role: .bot))
        }
    }
    
    
}
