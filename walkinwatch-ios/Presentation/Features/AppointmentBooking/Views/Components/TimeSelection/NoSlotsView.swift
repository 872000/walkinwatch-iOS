//
//  NoSlotsView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import SwiftUI

struct NoSlotsView: View {
  var body: some View {
    VStack(spacing: 16) {
      Spacer()
      Image(systemName: "calendar.badge.exclamationmark")
        .font(.system(size: 40))
        .foregroundColor(.gray)
      Text("No available slots")
        .font(.headline)
      Text("Please select another date")
        .font(.subheadline)
        .foregroundColor(.secondary)
      Spacer()
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)  // Force full size
    .padding()
  }
}