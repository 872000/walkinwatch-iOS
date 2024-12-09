//
//  TimeSlotsGrid.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import SwiftUI

struct TimeSlotsGrid: View {
  let timeSlots: [TimeSlot]
  @Binding var selectedTimeSlot: TimeSlot?
  let onHaptic: () -> Void
  private let primaryColor = Color.teal
  
  var body: some View {
    LazyVGrid(
      columns: [GridItem(.flexible()), GridItem(.flexible())],
      spacing: 16
    ) {
      ForEach(timeSlots) { slot in
        TimeSlotButton(
          slot: slot,
          isSelected: selectedTimeSlot?.time == slot.time,
          action: {
            withAnimation(.spring()) {
              selectedTimeSlot = slot
            }
            onHaptic()
          }
        )
        .frame(height: 60)
      }
    }
    .padding(.horizontal)
    .padding(.vertical, 8)
    .frame(minHeight: UIScreen.main.bounds.height * 0.4)
  }
}
