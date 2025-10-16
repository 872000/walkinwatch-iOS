//
//  BookingSuccessView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2025-10-16.
//

import SwiftUI
import EventKit
import EventKitUI
import UIKit

struct BookingSuccessView: View {
  let details: BookingSuccessDetails
  let onDismiss: () -> Void
  @StateObject private var calendarViewModel: BookingSuccessCalendarViewModel
  private let primaryColor = Color.teal

  init(details: BookingSuccessDetails, onDismiss: @escaping () -> Void) {
    self.details = details
    self.onDismiss = onDismiss
    _calendarViewModel = StateObject(wrappedValue: BookingSuccessCalendarViewModel(details: details))
  }
  
  var body: some View {
    NavigationView {
      VStack(spacing: 32) {
        successHeader
        appointmentSummary
        clinicSummary
        
        Spacer()
        
        actionButtons
        
        Text("You can review or manage this visit from My Appointments.")
          .font(.footnote)
          .foregroundColor(.secondary)
          .multilineTextAlignment(.center)
      }
      .padding(24)
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
      .background(Color(.systemGroupedBackground).ignoresSafeArea())
      .navigationTitle("Appointment Confirmed")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Close") {
            onDismiss()
          }
          .foregroundColor(primaryColor)
        }
      }
    }
    .sheet(isPresented: $calendarViewModel.isPresentingEventEditor) {
      if let event = calendarViewModel.eventToEdit {
        CalendarEventEditContainer(
          event: event,
          eventStore: calendarViewModel.eventStore
        ) { action, error in
          calendarViewModel.handleEventEditCompletion(action: action, error: error)
        }
      }
    }
    .alert(item: $calendarViewModel.alert) { alert in
      switch alert.action {
      case .openSettings:
        return Alert(
          title: Text(alert.title),
          message: Text(alert.message),
          primaryButton: .default(Text("Open Settings"), action: calendarViewModel.openSettings),
          secondaryButton: .cancel()
        )
      case .none:
        return Alert(
          title: Text(alert.title),
          message: Text(alert.message),
          dismissButton: .default(Text("OK"))
        )
      }
    }
  }
  
  private var successHeader: some View {
    VStack(spacing: 16) {
      Image(systemName: "checkmark.circle.fill")
        .resizable()
        .scaledToFit()
        .frame(width: 72, height: 72)
        .foregroundColor(primaryColor)
        .shadow(color: primaryColor.opacity(0.35), radius: 10, y: 6)
      
      Text("You're booked!")
        .font(.title2.weight(.semibold))
      
      Text("We’ve reserved your visit and notified the clinic.")
        .font(.subheadline)
        .foregroundColor(.secondary)
        .multilineTextAlignment(.center)
    }
  }
  
  private var appointmentSummary: some View {
    VStack(alignment: .leading, spacing: 16) {
      Label {
        VStack(alignment: .leading, spacing: 4) {
          Text(details.dateText)
            .font(.headline)
          Text("\(details.timeText) · \(details.timezoneLabel)")
            .font(.subheadline)
            .foregroundColor(.secondary)
        }
      } icon: {
        Image(systemName: "calendar")
          .foregroundColor(primaryColor)
      }
      
      Divider()
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(20)
    .background(
      RoundedRectangle(cornerRadius: 20, style: .continuous)
        .fill(Color(.systemBackground))
        .shadow(color: Color.black.opacity(0.05), radius: 12, y: 6)
    )
  }
  
  private var clinicSummary: some View {
    VStack(alignment: .leading, spacing: 16) {
      Label {
        VStack(alignment: .leading, spacing: 4) {
          Text(details.clinicName)
            .font(.headline)
          Text(details.clinicAddress)
            .font(.subheadline)
            .foregroundColor(.secondary)
        }
      } icon: {
        Image(systemName: "building.2.fill")
          .foregroundColor(primaryColor)
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(20)
    .background(
      RoundedRectangle(cornerRadius: 20, style: .continuous)
        .fill(Color(.systemBackground))
        .shadow(color: Color.black.opacity(0.05), radius: 12, y: 6)
    )
  }

  private var actionButtons: some View {
    VStack(spacing: 16) {
      Button(action: calendarViewModel.startAddToCalendarFlow) {
        Label("Add to Calendar", systemImage: "calendar.badge.plus")
          .font(.headline)
          .frame(maxWidth: .infinity)
          .frame(height: 56)
          .background(Color(.systemBackground))
          .foregroundColor(primaryColor)
          .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
              .stroke(primaryColor, lineWidth: 1.5)
          )
          .cornerRadius(16)
          .shadow(color: primaryColor.opacity(0.15), radius: 8, y: 4)
      }
      .accessibilityIdentifier("BookingSuccessView.AddToCalendarButton")
      
      Button(action: onDismiss) {
        Text("Done")
          .font(.headline)
          .frame(maxWidth: .infinity)
          .frame(height: 56)
          .background(primaryColor)
          .foregroundColor(.white)
          .cornerRadius(16)
          .shadow(color: primaryColor.opacity(0.25), radius: 8, y: 4)
      }
      .accessibilityIdentifier("BookingSuccessView.DoneButton")
    }
  }
}

@MainActor
final class BookingSuccessCalendarViewModel: ObservableObject {
  @Published var isPresentingEventEditor = false
  @Published var eventToEdit: EKEvent?
  @Published var alert: CalendarAlert?
  
  let eventStore: EKEventStore
  private let details: BookingSuccessDetails
  
  init(details: BookingSuccessDetails, eventStore: EKEventStore = EKEventStore()) {
    self.details = details
    self.eventStore = eventStore
  }
  
  func startAddToCalendarFlow() {
    Task { @MainActor in
      let status = EKEventStore.authorizationStatus(for: .event)
      
      if isAuthorized(status) {
        presentEditor()
        return
      }
      
      switch status {
      case .notDetermined:
        let granted = await requestAccess()
        if granted {
          presentEditor()
        } else {
          alert = CalendarAlert(
            title: "Calendar Access Denied",
            message: "We need permission to save this visit to your calendar. You can update access in Settings.",
            action: .openSettings
          )
        }
      case .denied, .restricted:
        alert = CalendarAlert(
          title: "Calendar Access Needed",
          message: "Please enable calendar access in Settings to add appointments to your calendar.",
          action: .openSettings
        )
      default:
        alert = CalendarAlert(
          title: "Calendar Unavailable",
          message: "Calendar access is currently unavailable on this device.",
          action: .none
        )
      }
    }
  }
  
  func handleEventEditCompletion(action: EKEventEditViewAction, error: Error?) {
    isPresentingEventEditor = false
    eventToEdit = nil
    
    if let error = error {
      alert = CalendarAlert(
        title: "Calendar Error",
        message: error.localizedDescription,
        action: .none
      )
      return
    }
    
    switch action {
    case .canceled:
      break
    case .saved:
      alert = CalendarAlert(
        title: "Added to Calendar",
        message: "Your appointment has been saved to your calendar.",
        action: .none
      )
    case .deleted:
      alert = CalendarAlert(
        title: "Event Removed",
        message: "The appointment event was removed from your calendar.",
        action: .none
      )
    @unknown default:
      alert = CalendarAlert(
        title: "Calendar Updated",
        message: "The calendar was updated.",
        action: .none
      )
    }
  }
  
  func openSettings() {
    guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
    UIApplication.shared.open(url)
  }
  
  private func presentEditor() {
    eventToEdit = makeEvent()
    isPresentingEventEditor = eventToEdit != nil
  }
  
  private func makeEvent() -> EKEvent? {
    let event = EKEvent(eventStore: eventStore)
    event.title = "Clinic Visit – \(details.clinicName)"
    event.startDate = details.startDate
    event.endDate = details.endDate
    event.timeZone = TimeZone(identifier: details.timezoneIdentifier)
    event.location = details.clinicAddress
    event.notes = "Reserved via Walk-In Watch."
    event.calendar = eventStore.defaultCalendarForNewEvents ?? eventStore.calendars(for: .event).first
    
    guard event.startDate <= event.endDate else {
      alert = CalendarAlert(
        title: "Calendar Error",
        message: "We couldn't determine the appointment length. Please add the event manually.",
        action: .none
      )
      return nil
    }
    
    return event
  }
  
  private func requestAccess() async -> Bool {
    await withCheckedContinuation { continuation in
      eventStore.requestAccess(to: .event) { granted, _ in
        continuation.resume(returning: granted)
      }
    }
  }
  
  private func isAuthorized(_ status: EKAuthorizationStatus) -> Bool {
    if #available(iOS 17.0, *) {
      return status == .authorized || status == .fullAccess || status == .writeOnly
    } else {
      return status == .authorized
    }
  }
}

struct CalendarAlert: Identifiable {
  enum Action {
    case none
    case openSettings
  }
  
  let id = UUID()
  let title: String
  let message: String
  let action: Action
}

struct CalendarEventEditContainer: UIViewControllerRepresentable {
  let event: EKEvent
  let eventStore: EKEventStore
  let onComplete: (EKEventEditViewAction, Error?) -> Void
  
  func makeCoordinator() -> Coordinator {
    Coordinator(onComplete: onComplete)
  }
  
  func makeUIViewController(context: Context) -> EKEventEditViewController {
    let controller = EKEventEditViewController()
    controller.event = event
    controller.eventStore = eventStore
    controller.editViewDelegate = context.coordinator
    return controller
  }
  
  func updateUIViewController(_ uiViewController: EKEventEditViewController, context: Context) {}
  
  final class Coordinator: NSObject, EKEventEditViewDelegate {
    private let onComplete: (EKEventEditViewAction, Error?) -> Void
    
    init(onComplete: @escaping (EKEventEditViewAction, Error?) -> Void) {
      self.onComplete = onComplete
    }
    
    func eventEditViewController(_ controller: EKEventEditViewController, didCompleteWith action: EKEventEditViewAction) {
      controller.dismiss(animated: true) {
        self.onComplete(action, nil)
      }
    }
  }
}
