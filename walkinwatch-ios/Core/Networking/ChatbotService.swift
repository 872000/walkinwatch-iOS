//
//  ChatbotService.swift
//  walkinwatch-ios
//
//  Created by Eli Munoz on 2025-10-09.
//

import Foundation

class ChatbotService {
    static let shared = ChatbotService()
    
    //ToDo: Appointment requests using AppointmentService
    
    //ToDo: Direct user to FAQ information using LLM?
    // TODO: Later integrate with LLM API
    func sendToLLM(message: String) async throws -> String {
        // Fake delay for demo
        try await Task.sleep(nanoseconds: 500_000_000)
        return "This will be replaced with actual LLM response for: \(message)"
    }
}

