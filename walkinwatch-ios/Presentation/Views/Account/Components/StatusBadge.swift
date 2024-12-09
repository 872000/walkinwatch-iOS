//
//  StatusBadge.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import SwiftUI

struct StatusBadge: View {
  let status: AppointmentStatus
  
  var body: some View {
    HStack(spacing: 6) {
      Circle()
        .fill(status.color)
        .frame(width: 8, height: 8)
      
      Text(status.displayText)
        .font(.subheadline.weight(.medium))
    }
    .padding(.horizontal, 12)
    .padding(.vertical, 6)
    .background(status.color.opacity(0.1))
    .foregroundColor(status.color)
    .clipShape(Capsule())
  }
}