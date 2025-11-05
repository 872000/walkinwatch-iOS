//
//  HeaderView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import SwiftUI

struct HeaderView: View {
  let date: Date
  let slotCount: Int
  
  var body: some View {
    ZStack {
      Color.white
      
      HStack {
        Text("Available Time Slots")
          .font(.title3)
          .fontWeight(.semibold)
          .lineLimit(1)
        
        Spacer()
        
        Text("\(slotCount) slots")
          .font(.caption)
          .foregroundColor(.secondary)
          .padding(.horizontal, 12)
          .padding(.vertical, 6)
          .background(Color.gray.opacity(0.1))
          .cornerRadius(12)
      }
      .padding(.horizontal)
    }
  }
}
