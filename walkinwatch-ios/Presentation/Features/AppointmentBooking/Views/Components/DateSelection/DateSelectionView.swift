//
//  DateSelectionView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import SwiftUI

struct DateSelectionView: View {
  @Binding var selectedQuickDateIndex: Int?
  @Binding var internalSelectedDate: Date
  let quickSelectDates: [Date]
  let calendarRange: ClosedRange<Date>
  let onHaptic: () -> Void
  let clinic: Clinic
  let clinicTimezoneIdentifier: String

  private var clinicTimeZone: TimeZone {
    TimeZone(identifier: clinicTimezoneIdentifier) ?? .current
  }
  
  private var clinicCalendar: Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = clinicTimeZone
    return calendar
  }
  
  @State private var showingCalendar = false
  
  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      if !quickSelectDates.isEmpty {
        ScrollViewReader { proxy in
          ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
              ForEach(Array(quickSelectDates.enumerated()), id: \.offset) { index, date in
                DateCell(
                  date: date,
                  isSelected: selectedQuickDateIndex == index,
                  hasAvailableSlots: hasAvailableSlots(for: date),
                  clinicTimezoneIdentifier: clinicTimezoneIdentifier
                )
                .id(index)
                .onTapGesture {
                  handleDateSelection(index: index, date: date, proxy: proxy)
                }
              }
            }
            .padding(.horizontal)
            .padding(.top, 12)
          }
        }
      }
      
      Button {
        showingCalendar = true
        onHaptic()
      } label: {
        HStack {
          VStack(alignment: .leading, spacing: 2) {
            Text("Select another date")
              .font(.headline)
              .foregroundColor(.primary)
            Text(dateDescription(for: internalSelectedDate))
              .font(.subheadline)
              .foregroundColor(.secondary)
          }
          Spacer()
          Image(systemName: "calendar")
            .font(.title3)
            .foregroundColor(.teal)
        }
        .padding()
        .background(
          RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(Color.teal.opacity(0.12))
        )
        .padding(.horizontal)
      }
    }
    .sheet(isPresented: $showingCalendar) {
      NavigationView {
        VStack(spacing: 0) {
          DatePicker(
            "Appointment date",
            selection: $internalSelectedDate,
            in: calendarRange,
            displayedComponents: [.date]
          )
          .datePickerStyle(.graphical)
          .labelsHidden()
          .padding()
          
          Spacer()
          
          Button("Done") {
            showingCalendar = false
          }
          .font(.headline)
          .frame(maxWidth: .infinity)
          .padding()
          .background(Color.teal.opacity(0.2))
          .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
          .padding()
        }
        .navigationTitle("Choose Date")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
          ToolbarItem(placement: .cancellationAction) {
            Button("Close") {
              showingCalendar = false
            }
          }
        }
      }
      .presentationDetents([.medium, .large])
    }
  }
  
  private func hasAvailableSlots(for date: Date) -> Bool {
    let calendar = clinicCalendar
    let dateComponents = calendar.dateComponents([.year, .month, .day], from: date)
    
    return clinic.availableTimeSlots?.contains { slot in
      guard slot.isAvailable else { return false }
      let slotComponents = calendar.dateComponents([.year, .month, .day], from: slot.date)
      return dateComponents == slotComponents
    } ?? false
  }
  
  private func handleDateSelection(index: Int, date: Date, proxy: ScrollViewProxy) {
    withAnimation(.spring()) {
      selectedQuickDateIndex = index
      let startOfDay = clinicCalendar.startOfDay(for: date)
      internalSelectedDate = startOfDay
      proxy.scrollTo(index, anchor: .center)
    }
    onHaptic()
  }
  
  private func dateDescription(for date: Date) -> String {
    let formatter = DateFormatter()
    formatter.calendar = clinicCalendar
    formatter.timeZone = clinicTimeZone
    formatter.dateStyle = .medium
    formatter.timeStyle = .none
    return formatter.string(from: date)
  }
}
