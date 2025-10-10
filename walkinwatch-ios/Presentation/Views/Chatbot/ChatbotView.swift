//
//  ChatbotView.swift
//  walkinwatch-ios
//
//  Created by Eli Munoz on 2025-10-08.
//

import SwiftUI

struct ChatbotView: View {
    @StateObject private var viewModel = ChatbotViewModel()
    
    // Define quick-select options
    private let options: [ChatOption] = [
        ChatOption(title: "Book Appointment", responsePreview: "Sure, I can help you book an appointment."),
        ChatOption(title: "Cancel Appointment", responsePreview: "Okay, let's look at your upcoming appointments."),
        ChatOption(title: "Clinic Info", responsePreview: "Which clinic would you like information about?"),
        ChatOption(title: "FAQ", responsePreview: "Here are some frequently asked questions:")
    ]
    
    var body: some View {
        VStack {
            
            //Top Navigation Bar
            HStack {
                
                //Dismiss button
                Button(action: {
                }) {
                    Image(systemName: "chevron.left")
                        .font(.title2)
                }
                Spacer()
                Text("Clinic Chatbot")
                    .font(.headline)
                Spacer()
                Image(systemName: "message.fill")
                    .opacity(0) // Balanced spacing placeholder
            }
            .padding()
            
            ScrollView {
                VStack(spacing: 12) {
                    
                    //If the person is a bot or not, show the speech bubble a certain way
                    ForEach(viewModel.messages) { message in
                        HStack {
                            if message.role == .bot {
                                ChatBubble(text: message.text, isBot: true)
                                Spacer()
                            } else {
                                Spacer()
                                ChatBubble(text: message.text, isBot: false)
                            }
                        }
                    }
                    
                    //If showOptions is true
                    if viewModel.showOptions {
                        VStack(spacing: 10) {
                            
                            //For each of the options they picked above, pass the option to the view model to call for the appropriate service
                            ForEach(options) { option in
                                Button(action: {
                                    viewModel.optionSelected(option)
                                }) {
                                    Text(option.title)
                                        .padding()
                                        .frame(maxWidth: .infinity)
                                        .background(Color.blue.opacity(0.1))
                                        .cornerRadius(10)
                                }
                            }
                        }
                        .padding(.top)
                    }
                }
                .padding()
            }
            
            // Input Area
            HStack {
                TextField("Type a message...", text: $viewModel.inputText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                Button(action: {
                    viewModel.sendUserMessage()
                }) {
                    Image(systemName: "paperplane.fill")
                }
            }
            .padding()
        }
    }
}

struct ChatBubble: View {
    let text: String
    let isBot: Bool
    
    var body: some View {
        Text(text)
            .padding()
            .background(isBot ? Color.gray.opacity(0.2) : Color.blue.opacity(0.2))
            .cornerRadius(12)
            .frame(maxWidth: UIScreen.main.bounds.width * 0.7, alignment: isBot ? .leading : .trailing)
    }
}
