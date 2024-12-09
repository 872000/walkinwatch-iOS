//
//  DateCell.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import SwiftUI

struct DateCell: View {
  let date: Date
  let isSelected: Bool
  let hasAvailableSlots: Bool
  private let primaryColor = Color.teal
  
  var body: some View {
    VStack(spacing: 8) {
      Text(dayOfWeek)
        .font(.caption)
        .foregroundColor(isSelected ? .white : .secondary)
      Text(dayNumber)
        .font(.title3)
        .fontWeight(.semibold)
      
      Circle()
        .fill(hasAvailableSlots 
              ? (isSelected ? .white : .green)
              : Color.red)
        .frame(width: 6, height: 6)
        .opacity(isSelected ? 1 : 0.8)
        .shadow(color: hasAvailableSlots 
                ? (isSelected ? .white.opacity(0.5) : .green.opacity(0.3))
                : .red.opacity(0.3),
                radius: 2, x: 0, y: 1)
    }
    .frame(width: 45, height: 70)
    .background(isSelected ? primaryColor : Color.gray.opacity(0.1))
    .foregroundColor(isSelected ? .white : .primary)
    .cornerRadius(12)
  }
  
  private var dayOfWeek: String {
    date.formatted(.dateTime.weekday(.abbreviated))
  }
  
  private var dayNumber: String {
    date.formatted(.dateTime.day())
  }
}