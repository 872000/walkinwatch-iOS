//
//  TimeSlotSelectionView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import SwiftUI

struct TimeSlotSelectionView: View {
  let selectedDate: Date
  @Binding var selectedTimeSlot: TimeSlot?
  let timeSlots: [TimeSlot]
  let onHaptic: () -> Void
  private let primaryColor = Color.teal
  
  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      HeaderView(date: selectedDate, slotCount: timeSlots.count)
        .frame(height: 80)
      
      ScrollView {
        if timeSlots.isEmpty {
          NoSlotsView()
            .frame(minHeight: UIScreen.main.bounds.height * 0.4)
        } else {
          TimeSlotsGrid(
            timeSlots: timeSlots,
            selectedTimeSlot: $selectedTimeSlot,
            onHaptic: onHaptic
          )
        }
      }
    }
    .frame(maxHeight: .infinity)
  }
}
