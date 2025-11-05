//
//  AppointmentBookingContent.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import SwiftUI

struct AppointmentBookingContent: View {
  let clinic: Clinic
  @Binding var selectedTimeSlot: TimeSlot?
  @Binding var selectedQuickDateIndex: Int?
  @Binding var internalSelectedDate: Date
  let onConfirm: (TimeSlot) -> Void
  @ObservedObject var viewModel: AppointmentBookingViewModel
  let timeSlots: [TimeSlot]
  let quickSelectDates: [Date]
  let calendarRange: ClosedRange<Date>
  let onHaptic: () -> Void
  
  var body: some View {
    VStack(spacing: 0) {
      DateSelectionView(
        selectedQuickDateIndex: $selectedQuickDateIndex,
        internalSelectedDate: $internalSelectedDate,
        quickSelectDates: quickSelectDates,
        calendarRange: calendarRange,
        onHaptic: onHaptic,
        clinic: clinic,
        clinicTimezoneIdentifier: clinic.timezone
      )
      
      TimeSlotSelectionView(
        selectedDate: internalSelectedDate,
        selectedTimeSlot: $selectedTimeSlot,
        timeSlots: timeSlots,
        onHaptic: onHaptic
      )
      
      BookingButton(
        isEnabled: selectedTimeSlot != nil,
        isLoading: viewModel.isLoading,
        action: {
          guard let slot = selectedTimeSlot else { return }
          onHaptic()
          onConfirm(slot)
        }
      )
      .padding()
    }
  }
}
