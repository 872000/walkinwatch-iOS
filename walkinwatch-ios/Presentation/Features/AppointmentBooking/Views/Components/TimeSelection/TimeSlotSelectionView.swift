//
//  TimeSlotSelectionView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import SwiftUI

struct TimeSlotSelectionView: View {
  private static let scrollHintDefaultsKey = "TimeSlotSelectionScrollHintSeen"
  
  let selectedDate: Date
  @Binding var selectedTimeSlot: TimeSlot?
  let timeSlots: [TimeSlot]
  let onHaptic: () -> Void
  @State private var showScrollHint = false
  
  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      HeaderView(date: selectedDate, slotCount: timeSlots.count)
        .frame(height: 80)
      
      ZStack(alignment: .bottom) {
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
        .simultaneousGesture(
          DragGesture().onChanged { _ in
            hideScrollHint()
          }
        )
        
        if showScrollHint {
          TimeSlotScrollHintOverlay()
            .padding(.horizontal, 32)
            .padding(.bottom, 24)
            .transition(.opacity)
            .allowsHitTesting(false)
        }
      }
    }
    .frame(maxHeight: .infinity)
    .onAppear {
      evaluateScrollHintVisibility()
    }
    .onChange(of: timeSlots.count) { _ in
      evaluateScrollHintVisibility()
    }
    .onChange(of: selectedTimeSlot) { _ in
      hideScrollHint()
    }
  }
  
  private func hideScrollHint() {
    guard showScrollHint else { return }
    withAnimation(.easeOut(duration: 0.25)) {
      showScrollHint = false
    }
  }
  
  private func evaluateScrollHintVisibility() {
    let dismissed = UserDefaults.standard.bool(forKey: TimeSlotSelectionView.scrollHintDefaultsKey)
    
    guard !dismissed, timeSlots.count > 6 else {
      showScrollHint = false
      return
    }
    
    UserDefaults.standard.setValue(true, forKey: TimeSlotSelectionView.scrollHintDefaultsKey)
    withAnimation(.easeInOut(duration: 0.25)) {
      showScrollHint = true
    }
  }
}

private struct TimeSlotScrollHintOverlay: View {
  @State private var animate = false
  
  var body: some View {
    VStack(spacing: 8) {
      Image(systemName: "chevron.compact.down")
        .font(.system(size: 30, weight: .medium))
        .foregroundColor(.secondary)
        .offset(y: animate ? 6 : 0)
        .animation(
          Animation.easeInOut(duration: 1.1).repeatForever(autoreverses: true),
          value: animate
        )
      
      Text("Swipe up to see more times")
        .font(.caption)
        .fontWeight(.semibold)
        .foregroundColor(.secondary)
    }
    .frame(maxWidth: .infinity)
    .padding(.vertical, 18)
    .background(
      LinearGradient(
        gradient: Gradient(colors: [
          Color.white.opacity(0),
          Color.white.opacity(0.95)
        ]),
        startPoint: .top,
        endPoint: .bottom
      )
    )
    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    .onAppear {
      animate = true
    }
  }
}
