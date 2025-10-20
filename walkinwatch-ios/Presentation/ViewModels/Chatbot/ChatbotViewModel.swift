//
//  ChatbotViewModel.swift
//  walkinwatch-ios
//
//  Created by Eli Munoz on 2025-10-08.
//
//import Foundation
//
//@MainActor
//class ChatbotViewModel: ObservableObject {
//    @Published var messages: [ChatMessage] = []
//    @Published var options: [ChatOption] = [
//        .init(title: "Book an Appointment", profile: "chatbot_booking", requiresClinic: true),
//        .init(title: "Clinic Information", profile: "chatbot_info", requiresClinic: true),
//        .init(title: "FAQ", profile: "chatbot_faq", requiresClinic: false)
//    ]
//    @Published var showOptions = false
//    @Published var isTyping = false
//    
//    @Published var selectedClinic: Clinic?
//    @Published var showClinicSelection = false
//
//
//    func onAppear() {
//        Task {
//            await loadInitialGreeting()
//        }
//    }
//
//    private func loadInitialGreeting() async {
//        isTyping = true
//        do {
//            // First message – triggers backend greeting
//            let reply = try await ChatbotService.shared.sendMessage(message: "", profile: "chatbot_booking")
//            messages.append(ChatMessage(text: reply, role: .assistant))
//            showOptions = true
//        } catch {
//            messages.append(ChatMessage(text: "Error connecting to chatbot.", role: .assistant))
//        }
//        isTyping = false
//    }
//
//    func optionSelected(_ option: ChatOption) {
//        Task {
//            showOptions = false
//            messages.append(ChatMessage(text: option.title, role: .user))
//            isTyping = true
//
//            do {
//                // Send this selected text as the message payload
//                let reply = try await ChatbotService.shared.sendMessage(message: option.title)
//                messages.append(ChatMessage(text: reply, role: .assistant))
//                showOptions = true // Show buttons again OR update dynamically later
//            } catch {
//                messages.append(ChatMessage(text: "Something went wrong.", role: .assistant))
//            }
//
//            isTyping = false
//        }
//    }
//}

import Foundation
import SwiftUI

@MainActor
class ChatbotViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var options: [ChatOption] = [
        .init(title: "Book an Appointment", profile: "chatbot_booking", requiresClinic: true),
        .init(title: "Clinic Information", profile: "chatbot_info", requiresClinic: true),
        .init(title: "FAQ", profile: "chatbot_faq", requiresClinic: false)
    ]
    @Published var showOptions = false
    @Published var isTyping = false

    @Published var selectedClinic: Clinic?
    @Published var showClinicSelection = false

    func onAppear() {
        Task {
            await loadInitialGreeting()
        }
    }

    //When the bot first loads
    private func loadInitialGreeting() async {
        isTyping = true
        do {
            let initialOption = ChatOption(title: "Hello", profile: "default", requiresClinic: false)
            let reply = try await ChatbotService.shared.sendMessage(message: "Hello", option: initialOption)
            messages.append(ChatMessage(text: reply, role: .assistant))
            showOptions = true
        } catch {
            messages.append(ChatMessage(text: "Error connecting to chatbot.", role: .assistant))
        }
        isTyping = false
    }


    //From what user selects, what prompt will be used
    func optionSelected(_ option: ChatOption) {
        Task {
            showOptions = false
            messages.append(ChatMessage(text: option.title, role: .user))
            isTyping = true

            do {
                let reply = try await ChatbotService.shared.sendMessage(message: option.title, option: option)
                messages.append(ChatMessage(text: reply, role: .assistant))
                showOptions = true
            } catch {
                messages.append(ChatMessage(text: "Something went wrong.", role: .assistant))
            }

            isTyping = false
        }
    }
}
