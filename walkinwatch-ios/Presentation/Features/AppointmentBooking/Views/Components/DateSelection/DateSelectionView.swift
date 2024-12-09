//
//  DateSelectionView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import SwiftUI

struct DateSelectionView: View {
  @Binding var selectedDateIndex: Int
  @Binding var internalSelectedDate: Date
  let nextSevenDays: [Date]
  let timeSlots: [TimeSlot]
  let onHaptic: () -> Void
  let clinic: Clinic
  private let primaryColor = Color.teal
  
  var body: some View {
    ScrollViewReader { proxy in
      ScrollView(.horizontal, showsIndicators: false) {
        HStack(spacing: 12) {
          ForEach(nextSevenDays.indices, id: \.self) { index in
            let date = nextSevenDays[index]
            DateCell(
              date: date,
              isSelected: selectedDateIndex == index,
              hasAvailableSlots: hasAvailableSlots(for: date)
            )
            .id(index)
            .onTapGesture {
              handleDateSelection(index: index, proxy: proxy)
            }
          }
        }
        .padding()
      }
    }
  }
  
  private func hasAvailableSlots(for date: Date) -> Bool {
    let calendar = Calendar.current
    let dateComponents = calendar.dateComponents([.year, .month, .day], from: date)
    
    return clinic.availableTimeSlots?.contains { slot in
      let slotComponents = calendar.dateComponents([.year, .month, .day], from: slot.date)
      return dateComponents == slotComponents
    } ?? false
  }
  
  private func handleDateSelection(index: Int, proxy: ScrollViewProxy) {
    withAnimation(.spring()) {
      selectedDateIndex = index
      let calendar = Calendar.current
      if let dateWithoutTime = calendar.date(from: calendar.dateComponents([.year, .month, .day], from: nextSevenDays[index])) {
        internalSelectedDate = dateWithoutTime
      }
      proxy.scrollTo(index, anchor: .center)
    }
    onHaptic()
  }
}
