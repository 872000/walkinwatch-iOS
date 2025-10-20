//
//  ChatbotPopupView.swift
//  walkinwatch-ios
//
//  Created by Eli Munoz on 2025-10-20.
//

import Foundation
import SwiftUI

struct ChatBotPopupView: View {
    @Binding var isPresented: Bool

    var body: some View {
        VStack(spacing: 0) {
            
            // Top Navigation Header
            HStack {
                Spacer()
                Text("ChatBot Assistance")
                    .font(.headline)
                    .multilineTextAlignment(.center)
                Spacer()
                Button(action: {
                    withAnimation {
                        isPresented = false
                    }
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.red)
                        .font(.title2)
                }
            }
            .padding()
            Divider()

            // Chat content
            ChatbotView()
        }
    }
}
