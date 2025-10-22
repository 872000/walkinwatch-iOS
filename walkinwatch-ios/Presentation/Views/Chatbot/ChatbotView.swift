//
//  ChatbotView.swift
//  walkinwatch-ios
//
//  Created by Eli Munoz on 2025-10-08.
//

import SwiftUI

struct ChatbotView: View {
    @StateObject var viewModel: ChatbotViewModel
    
    //This struct provides the actual view of the chatbot with user and bot chat bubbles.

    var body: some View {
        VStack {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(viewModel.messages) { message in
                            if !message.text.isEmpty {
                                HStack {
                                    if message.role == .assistant {
                                        ChatBubble(text: message.text, isBot: true)
                                        Spacer()
                                    } else {
                                        Spacer()
                                        ChatBubble(text: message.text, isBot: false)
                                    }
                                }
                                .id(message.id)
                            }
                        }

                        if viewModel.isTyping {
                            HStack {
                                Text("Chatbot is typing...")
                                    .font(.footnote)
                                    .foregroundColor(.gray)
                                Spacer()
                            }
                            .padding(.top, 6)
                            .transition(.opacity)
                            .id("typingIndicator")
                        }

                        if viewModel.showOptions && !viewModel.isTyping {
                            VStack(spacing: 10) {
                                ForEach(viewModel.currentOptions) { option in
                                    Button(action: {
                                        handleOptionTap(option)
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
                    .onChange(of: viewModel.messages) { _ in
                        scrollToBottom(proxy: proxy)
                    }
                    .onChange(of: viewModel.isTyping) { _ in
                        scrollToBottom(proxy: proxy)
                    }
                }
            }
        }
        .onAppear { viewModel.onAppear() }
    }

    private func scrollToBottom(proxy: ScrollViewProxy) {
        DispatchQueue.main.async {
            if viewModel.isTyping {
                proxy.scrollTo("typingIndicator", anchor: .bottom)
            } else if let last = viewModel.messages.last(where: { !$0.text.isEmpty }) {
                proxy.scrollTo(last.id, anchor: .bottom)
            }
        }
    }

    private func handleOptionTap(_ option: ChatOption) {
        switch option.profile {
        case "clinic_option":
            Task { await viewModel.userSelectedClinicForBooking(name: option.title) }
        case "date_option":
            Task { await viewModel.userSelectedDateForBooking(option.title) }
        case "time_option":
            Task { await viewModel.userSelectedTimeForBooking(option.title) }
        default:
            viewModel.optionSelected(option)
        }
    }
}

// Chat Bubble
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
