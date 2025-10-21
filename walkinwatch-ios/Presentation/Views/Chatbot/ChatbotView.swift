//
//  ChatbotView.swift
//  walkinwatch-ios
//
//  Created by Eli Munoz on 2025-10-08.
//
//
//import SwiftUI
//
//struct ChatbotView: View {
//    @StateObject private var viewModel = ChatbotViewModel()
//
//    var body: some View {
//        VStack {
//            // Chat messages
//            ScrollViewReader { proxy in
//                ScrollView {
//                    VStack(spacing: 12) {
//                        ForEach(viewModel.messages) { message in
//                            // Only show bubble if there's text
//                            if !message.text.isEmpty {
//                                HStack {
//                                    if message.role == .assistant {
//                                        ChatBubble(text: message.text, isBot: true)
//                                        Spacer()
//                                    } else {
//                                        Spacer()
//                                        ChatBubble(text: message.text, isBot: false)
//                                    }
//                                }
//                                .id(message.id) // important for scrolling
//                            }
//                        }
//
//                        // Typing Indicator
//                        if viewModel.isTyping {
//                            HStack {
//                                Text("Chatbot is typing...")
//                                    .font(.footnote)
//                                    .foregroundColor(.gray)
//                                Spacer()
//                            }
//                            .padding(.top, 6)
//                            .transition(.opacity)
//                            .id("typingIndicator") // for scrolling to bottom
//                        }
//
//                        // Quick options
//                        if viewModel.showOptions && !viewModel.isTyping {
//                            VStack(spacing: 10) {
//                                ForEach(viewModel.options) { option in
//                                    Button(action: {
//                                        viewModel.optionSelected(option)
//                                    }) {
//                                        Text(option.title)
//                                            .padding()
//                                            .frame(maxWidth: .infinity)
//                                            .background(Color.blue.opacity(0.1))
//                                            .cornerRadius(10)
//                                    }
//                                }
//                            }
//                            .padding(.top)
//                        }
//                    }
//                    .padding()
//                    .onChange(of: viewModel.messages) { _ in
//                        scrollToBottom(proxy: proxy)
//                    }
//                    .onChange(of: viewModel.isTyping) { _ in
//                        scrollToBottom(proxy: proxy)
//                    }
//                }
//            }
//        }
//        .onAppear {
//            viewModel.onAppear()
//        }
//    }
//
//    // Helper to scroll to the last message or typing indicator
//    private func scrollToBottom(proxy: ScrollViewProxy) {
//        DispatchQueue.main.async {
//            if viewModel.isTyping {
//                proxy.scrollTo("typingIndicator", anchor: .bottom)
//            } else if let last = viewModel.messages.last(where: { !$0.text.isEmpty }) {
//                proxy.scrollTo(last.id, anchor: .bottom)
//            }
//        }
//    }
//}
//
//// Chat Bubble
//struct ChatBubble: View {
//    let text: String
//    let isBot: Bool
//
//    var body: some View {
//        Text(text)
//            .padding()
//            .background(isBot ? Color.gray.opacity(0.2) : Color.blue.opacity(0.2))
//            .cornerRadius(12)
//            .frame(maxWidth: UIScreen.main.bounds.width * 0.7, alignment: isBot ? .leading : .trailing)
//    }
//}
//
//// Preview
//struct ChatbotView_Previews: PreviewProvider {
//    static var previews: some View {
//        ChatbotView()
//    }
//}
//

import SwiftUI

struct ChatbotView: View {
    @StateObject var viewModel: ChatbotViewModel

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
                                ForEach(viewModel.options) { option in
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
