//
//  ChatbotView.swift
//  walkinwatch-ios
//
//  Created by Eli Munoz on 2025-10-08.
//

import SwiftUI

struct ChatbotView: View {
    @StateObject private var viewModel = ChatbotViewModel()

    var body: some View {
        VStack {

            // Chat messages
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(viewModel.messages) { message in
                            HStack {
                                if message.role == .assistant {
                                    ChatBubble(text: message.text, isBot: true)
                                    Spacer()
                                } else {
                                    Spacer()
                                    ChatBubble(text: message.text, isBot: false)
                                }
                            }
                        }

                        // Typing Indicator
                        if viewModel.isTyping {
                            HStack {
                                Text("Chatbot is typing...")
                                    .font(.footnote)
                                    .foregroundColor(.gray)
                                Spacer()
                            }
                            .padding(.top, 6)
                        }

                        // Quick options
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
                                    }//Button
                                }//ForEach
                            }//VStack
                            .padding(.top)
                        }//VStack
                    }//VStack
                    .padding()
                    .onChange(of: viewModel.messages.count) { _ in
                        if let last = viewModel.messages.last {
                            withAnimation {
                                proxy.scrollTo(last.id, anchor: .bottom)
                            }
                        }//WithAnimation
                    }//On Change
                }//ScrollView
            }//ScrollViewReader
        }
        .onAppear {
            viewModel.onAppear()
        }
    }//END OF body
}//END of view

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

//Preview
struct ChatbotView_Previews: PreviewProvider {
    static var previews: some View {
        ChatbotView()
    }
}
