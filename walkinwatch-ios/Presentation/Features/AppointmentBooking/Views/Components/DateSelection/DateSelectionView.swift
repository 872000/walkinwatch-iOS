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
  let onHaptic: () -> Void
  let clinic: Clinic
  let clinicTimezoneIdentifier: String
  private let primaryColor = Color.teal

  private var clinicTimeZone: TimeZone {
    TimeZone(identifier: clinicTimezoneIdentifier) ?? .current
  }
  
  var body: some View {
    ScrollViewReader { proxy in
      ScrollView(.horizontal, showsIndicators: false) {
        HStack(spacing: 12) {
          ForEach(nextSevenDays.indices, id: \.self) { index in
            let date = nextSevenDays[index]
            DateCell(
              date: date,
              isSelected: selectedDateIndex == index,
              hasAvailableSlots: hasAvailableSlots(for: date),
              clinicTimezoneIdentifier: clinicTimezoneIdentifier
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
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = clinicTimeZone
    let dateComponents = calendar.dateComponents([.year, .month, .day], from: date)
    
    return clinic.availableTimeSlots?.contains { slot in
      guard slot.isAvailable else { return false }
      let slotComponents = calendar.dateComponents([.year, .month, .day], from: slot.date)
      return dateComponents == slotComponents
    } ?? false
  }
  
  private func handleDateSelection(index: Int, proxy: ScrollViewProxy) {
    withAnimation(.spring()) {
      selectedDateIndex = index
      var calendar = Calendar(identifier: .gregorian)
      calendar.timeZone = clinicTimeZone
      let targetDate = nextSevenDays[index]
      let startOfDay = calendar.startOfDay(for: targetDate)
      internalSelectedDate = startOfDay
      proxy.scrollTo(index, anchor: .center)
    }
    onHaptic()
  }
}
