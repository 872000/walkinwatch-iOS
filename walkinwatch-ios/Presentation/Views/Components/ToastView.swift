//
//  ToastView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-08.
//

import SwiftUI

struct Toast: Equatable {
  let message: String
  let type: ToastType
  
  enum ToastType {
    case success
    case error
    
    var backgroundColor: Color {
      switch self {
      case .success: return .green
      case .error: return .red
      }
    }
    
    var icon: String {
      switch self {
      case .success: return "checkmark.circle.fill"
      case .error: return "exclamationmark.circle.fill"
      }
    }
  }
}

struct ToastView: View {
  let toast: Toast
  let onDismiss: () -> Void
  @State private var offset: CGFloat = -100
  
  var body: some View {
    HStack(spacing: 12) {
      Image(systemName: toast.type.icon)
        .foregroundColor(.white)
      
      Text(toast.message)
        .foregroundColor(.white)
        .font(.subheadline)
        .fontWeight(.medium)
      
      Spacer()
    }
    .padding(.horizontal, 16)
    .padding(.vertical, 12)
    .background(
      toast.type.backgroundColor
        .opacity(0.95)
    )
    .clipShape(RoundedRectangle(cornerRadius: 12))
    .shadow(color: .black.opacity(0.1), radius: 10, y: 5)
    .padding(.horizontal, 16)
    .padding(.top, 8)
    .offset(y: offset)
    .onAppear {
      withAnimation(.spring()) {
        offset = 0
      }
      
      // Dismiss after 2 seconds
      DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
        withAnimation(.spring()) {
          offset = -100
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
          onDismiss()
        }
      }
    }
  }
}
