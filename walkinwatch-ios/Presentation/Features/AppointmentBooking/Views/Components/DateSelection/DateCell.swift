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
  
  var body: some View {
    VStack(spacing: 8) {
      Text(dayOfWeek)
        .font(.caption)
        .foregroundColor(isSelected ? .white : .secondary)
      Text(dayNumber)
        .font(.title3)
        .fontWeight(.semibold)
      
      Circle()
        .fill(hasAvailableSlots ? Color.green : Color.red)
        .frame(width: 6, height: 6)
        .opacity(0.8)
    }
    .frame(width: 45, height: 70)
    .background(isSelected ? Color.blue : Color.gray.opacity(0.1))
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