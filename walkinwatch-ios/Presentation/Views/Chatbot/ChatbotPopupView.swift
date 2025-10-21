//
//  ChatbotPopupView.swift
//  walkinwatch-ios
//
//  Created by Eli Munoz on 2025-10-20.
//
//
//import SwiftUI
//
//struct ChatBotPopupView: View {
//    @Binding var isPresented: Bool
//
//    var body: some View {
//        VStack(spacing: 0) {
//
//            // Top Navigation Header
//            HStack {
//                Spacer()
//                Text("ChatBot Assistance")
//                    .font(.headline)
//                    .multilineTextAlignment(.center)
//                Spacer()
//                Button(action: {
//                    withAnimation {
//                        isPresented = false
//                    }
//                }) {
//                    Image(systemName: "xmark.circle.fill")
//                        .foregroundColor(.red)
//                        .font(.title2)
//                }
//            }
//            .padding()
//            Divider()
//
//            // Chat content
//            ChatbotView(viewModel: )
//                .frame(maxHeight: .infinity)
//        }
//        .background(Color(.systemBackground))
//        .cornerRadius(16)
//        .shadow(radius: 10)
//        .padding()
//    }
//}
//
//// Preview
//struct ChatBotPopupView_Previews: PreviewProvider {
//    @State static var isPresented = true
//    static var previews: some View {
//        let contentVM = ContentViewModel(locationManager: LocationManager())
//        ChatBotPopupView(isPresented: $isPresented)
//    }
//}
import SwiftUI

struct ChatBotPopupView: View {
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
                Button(action: { isPresented = false }) {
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
        .cornerRadius(16)
        .shadow(radius: 10)
        .padding()
    }
}
