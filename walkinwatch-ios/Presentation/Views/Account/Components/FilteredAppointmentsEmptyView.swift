//
//  FilteredAppointmentsEmptyView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-12.
//

import SwiftUI

struct FilteredAppointmentsEmptyView: View {
  let hasActiveFilters: Bool
  let onResetFilters: () -> Void
  private let accentColor = Color.teal
  
  var body: some View {
    VStack(spacing: 16) {
      EmptyStateView(
        systemImageName: "line.3.horizontal.decrease.circle",
        title: "No appointments match your filters",
        message: messageText,
        layout: .stacked,
        backgroundStyle: .pill
      )
      .accessibilityElement(children: .contain)
      
      if hasActiveFilters {
        Button(action: onResetFilters) {
          Label("Reset Filters", systemImage: "arrow.uturn.left")
            .font(.subheadline.weight(.semibold))
            .foregroundColor(accentColor)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .background(
              RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(accentColor.opacity(0.12))
            )
        }
        .buttonStyle(.plain)
        .accessibilityHint("Clear all filters and show every appointment.")
      }
    }
    .padding(.horizontal, 20)
    .padding(.vertical, 24)
  }
  
  private var messageText: String {
    hasActiveFilters
      ? "Adjust or reset your filters to bring back hidden appointments."
      : "There are no appointments to display right now."
  }
}

#Preview {
  FilteredAppointmentsEmptyView(hasActiveFilters: true, onResetFilters: {})
    .padding()
    .background(Color(.systemGroupedBackground))
}
