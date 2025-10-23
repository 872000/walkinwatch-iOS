//
//  ChatbotPopupView.swift
//  walkinwatch-ios
//
//  Created by Eli Munoz on 2025-10-20.
//
//
import SwiftUI

struct ChatBotPopupView: View {
    
    //This struct provides the container pop-up (on the contentview) for the main chat bot.
    
    @Binding var isPresented: Bool
    @StateObject private var viewModel: ChatbotViewModel

    init(isPresented: Binding<Bool>, contentViewModel: ContentViewModel, appointmentsViewModel: AppointmentsViewModel) {
        self._isPresented = isPresented
        let vm = ChatbotViewModel()
        vm.contentViewModel = contentViewModel
        vm.appointmentsViewModel = appointmentsViewModel
        self._viewModel = StateObject(wrappedValue: vm)
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header + close button
            HStack {
                Spacer()
                Text("ChatBot Assistance").font(.headline)
                Spacer()
                Button(action: {
                    Task {
                        // Send exit message first
                        await viewModel.onExit()
                        try? await Task.sleep(nanoseconds: 3_000_000_000) //3 seconds delay for them to see the message
                        await MainActor.run {
                            isPresented = false
                        }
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
            ChatbotView(viewModel: viewModel)
                .frame(maxHeight: .infinity)
        }
        .background(Color(.systemBackground))
        .padding()
    }
}
