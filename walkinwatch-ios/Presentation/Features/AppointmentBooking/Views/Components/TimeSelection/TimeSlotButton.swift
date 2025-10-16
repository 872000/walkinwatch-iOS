//
//  TimeSlotButton.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import SwiftUI

struct TimeSlotButton: View {
  let slot: TimeSlot
  let isSelected: Bool
  let action: () -> Void
  private let primaryColor = Color.teal
  
  var body: some View {
    Button(action: {
      withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
        action()
      }
    }) {
      Text(slot.displayTime)
        .font(.system(.body, design: .rounded))
        .fontWeight(isSelected ? .bold : .medium)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
          RoundedRectangle(cornerRadius: 12)
            .fill(isSelected ? 
                  LinearGradient(colors: [primaryColor, primaryColor.opacity(0.8)], startPoint: .top, endPoint: .bottom) : 
                    LinearGradient(colors: [.gray.opacity(0.1), .gray.opacity(0.1)], startPoint: .top, endPoint: .bottom)
                 )
        )
        .foregroundColor(isSelected ? .white : .primary)
        .overlay(
          RoundedRectangle(cornerRadius: 12)
            .stroke(isSelected ? primaryColor.opacity(0.5) : Color.gray.opacity(0.2), lineWidth: isSelected ? 2 : 1)
        )
        .shadow(
          color: isSelected ? primaryColor.opacity(0.3) : .clear,
          radius: 8,
          x: 0,
          y: isSelected ? 4 : 0
        )
    }
    .buttonStyle(PlainButtonStyle())
  }
}
