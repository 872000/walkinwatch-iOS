//
//  ChatbotViewModel.swift
//  walkinwatch-ios
//
//  Created by Eli Munoz on 2025-10-08.
//
//
//import Foundation
//import SwiftUI
//
//@MainActor
//class ChatbotViewModel: ObservableObject {
//    @Published var messages: [ChatMessage] = []
//    @Published var options: [ChatOption] = [
//        .init(title: "Book an Appointment", profile: "chatbot_booking", requiresClinic: true),
//        .init(title: "Clinic Information", profile: "chatbot_info", requiresClinic: true),
//        .init(title: "FAQ", profile: "chatbot_faq", requiresClinic: false)
//    ]
//    @Published var showOptions = false
//    @Published var isTyping = false
//
//    @Published var selectedClinic: Clinic?
//    @Published var showClinicSelection = false
//
//    func onAppear() {
//        Task {
//            await loadInitialGreeting()
//        }
//    }
//
//    // Initial greeting from the bot
//    private func loadInitialGreeting() async {
//        isTyping = true
//        do {
//            let initialOption = ChatOption(title: "Hello", profile: "default", requiresClinic: false)
//
//            // Prepare an empty assistant message first
//            var assistantMessage = ChatMessage(text: "", role: .assistant)
//            messages.append(assistantMessage)
//
//            // Streaming response
//            _ = try await ChatbotService.shared.sendMessage(message: "Hello", option: initialOption) { [weak self] chunk in
//                guard let self = self else { return }
//                if let index = self.messages.firstIndex(where: { $0.id == assistantMessage.id }) {
//                    self.messages[index].text += chunk
//                }
//            }
//
//            showOptions = true
//        } catch {
//            messages.append(ChatMessage(text: "Error connecting to chatbot.", role: .assistant))
//        }
//        isTyping = false
//    }
//
//    // When user selects an option
//    func optionSelected(_ option: ChatOption) {
//        Task {
//            showOptions = false
//            messages.append(ChatMessage(text: option.title, role: .user))
//            isTyping = true
//
//            // Append a placeholder assistant message
//            var assistantMessage = ChatMessage(text: "", role: .assistant)
//            messages.append(assistantMessage)
//
//            do {
//                _ = try await ChatbotService.shared.sendMessage(message: option.title, option: option) { [weak self] chunk in
//                    guard let self = self else { return }
//                    if let index = self.messages.firstIndex(where: { $0.id == assistantMessage.id }) {
//                        self.messages[index].text += chunk
//                    }
//                }
//
//                showOptions = true
//            } catch {
//                if let index = messages.firstIndex(where: { $0.id == assistantMessage.id }) {
//                    messages[index].text = "Something went wrong."
//                } else {
//                    messages.append(ChatMessage(text: "Something went wrong.", role: .assistant))
//                }
//            }
//
//            isTyping = false
//        }
//    }
//}
//


import Foundation
import SwiftUI


@MainActor
class ChatbotViewModel: ObservableObject {
    // MARK: - Chat state
    @Published var messages: [ChatMessage] = []
    @Published var options: [ChatOption] = [
        .init(title: "Book an Appointment", profile: "chatbot_booking", requiresClinic: true),
        .init(title: "Clinic Information", profile: "chatbot_info", requiresClinic: true),
        .init(title: "FAQ", profile: "chatbot_faq", requiresClinic: false)
    ]
    @Published var showOptions = false
    @Published var isTyping = false

    // MARK: - Booking flow state
    private var bookingSelectedClinic: Clinic?
    private var bookingSelectedDate: Date?
    private var bookingSelectedTimeSlot: AvailableTimeSlot?

    // MARK: - References to other VMs (assign from parent)
    var contentViewModel: ContentViewModel!
    var appointmentsViewModel: AppointmentsViewModel!

    // MARK: - Lifecycle
    func onAppear() {
        Task { await loadInitialGreeting() }
    }

    // MARK: - Initial greeting
    private func loadInitialGreeting() async {
        isTyping = true
        defer { isTyping = false }

        do {
            let initialOption = ChatOption(title: "Hello", profile: "default", requiresClinic: false)
            var assistantMessage = ChatMessage(text: "", role: .assistant)
            messages.append(assistantMessage)

            _ = try await ChatbotService.shared.sendMessage(message: "Hello", option: initialOption) { [weak self] chunk in
                guard let self = self else { return }
                if let index = self.messages.firstIndex(where: { $0.id == assistantMessage.id }) {
                    self.messages[index].text += chunk
                }
            }

            showOptions = true
        } catch {
            messages.append(ChatMessage(text: "Error connecting to chatbot.", role: .assistant))
        }
    }

    // MARK: - Option selection
    func optionSelected(_ option: ChatOption) {
        Task {
            showOptions = false
            messages.append(ChatMessage(text: option.title, role: .user))

            if option.profile == "chatbot_booking" {
                await startBookingFlow()
                return
            }

            isTyping = true
            var assistantMessage = ChatMessage(text: "", role: .assistant)
            messages.append(assistantMessage)

            do {
                _ = try await ChatbotService.shared.sendMessage(message: option.title, option: option) { [weak self] chunk in
                    guard let self = self else { return }
                    if let index = self.messages.firstIndex(where: { $0.id == assistantMessage.id }) {
                        self.messages[index].text += chunk
                    }
                }

                showOptions = true
            } catch {
                if let index = messages.firstIndex(where: { $0.id == assistantMessage.id }) {
                    messages[index].text = "Something went wrong."
                } else {
                    messages.append(ChatMessage(text: "Something went wrong.", role: .assistant))
                }
            }

            isTyping = false
        }
    }

    // MARK: - Booking Flow
    private func startBookingFlow() async {
        guard contentViewModel != nil else {
            await sendAssistantMessage("Booking not available. Missing ContentViewModel.")
            return
        }
        await sendAssistantMessage("Let's book your appointment!")
        await selectBookingClinic()
    }

    private func selectBookingClinic() async {
        guard let clinics = contentViewModel?.filteredClinics, !clinics.isEmpty else {
            await sendAssistantMessage("No clinics available.")
            return
        }
        let clinicNames = clinics.map { $0.name }.joined(separator: ", ")
        await sendAssistantMessage("Please select a clinic: \(clinicNames)")
        showOptions = false
    }

    func userSelectedClinicForBooking(name: String) async {
        guard let clinic = contentViewModel.filteredClinics.first(where: { $0.name.lowercased() == name.lowercased() }) else {
            await sendAssistantMessage("Invalid clinic. Try again.")
            await selectBookingClinic()
            return
        }
        bookingSelectedClinic = clinic
        await sendAssistantMessage("You selected \(clinic.name). Please pick a date from the next 7 days.")
    }

    func userSelectedDateForBooking(_ date: Date) async {
        bookingSelectedDate = date
        await sendAssistantMessage("Great! Now choose a time slot.")
        await selectBookingTimeSlot()
    }

    private func selectBookingTimeSlot() async {
        guard let clinic = bookingSelectedClinic,
              let date = bookingSelectedDate else { return }

        let slots = clinic.availableTimeSlots?.filter {
            Calendar.current.isDate($0.date, inSameDayAs: date) && $0.isAvailable
        } ?? []

        if slots.isEmpty {
            await sendAssistantMessage("No available time slots for this date. Please select another date.")
            return
        }

        let slotStrings = slots.map { $0.time }.joined(separator: ", ")
        await sendAssistantMessage("Available time slots: \(slotStrings)")
    }

    func userSelectedTimeForBooking(_ time: String) async {
        guard let clinic = bookingSelectedClinic else { return }

        guard let slot = clinic.availableTimeSlots?.first(where: { $0.time == time && $0.isAvailable }) else {
            messages.append(ChatMessage(text: "Selected time slot is no longer available.", role: .assistant))
            return
        }

        bookingSelectedTimeSlot = slot
        await bookAppointment()
    }

    private func bookAppointment() async {
        guard let clinic = bookingSelectedClinic,
              let date = bookingSelectedDate,
              let slot = bookingSelectedTimeSlot else { return }

        await sendAssistantMessage("Booking your appointment at \(clinic.name) on \(formatDate(date)) at \(slot.time)...")

        guard let appointmentsVM = appointmentsViewModel else {
            await sendAssistantMessage("Unable to book appointment. Missing AppointmentsViewModel.")
            return
        }

        do {
            _ = try await AppointmentService.shared.bookAppointment(
                clinicId: clinic.id,
                date: date,
                timeSlot: slot.time
            )

            await appointmentsVM.forceRefresh()
            await sendAssistantMessage("✅ Appointment booked successfully!")
        } catch {
            await sendAssistantMessage("❌ Failed to book: \(error.localizedDescription)")
        }

        // Reset
        bookingSelectedClinic = nil
        bookingSelectedDate = nil
        bookingSelectedTimeSlot = nil
        showOptions = true
    }

    // MARK: - Helpers
    private func sendAssistantMessage(_ text: String) async {
        messages.append(ChatMessage(text: text, role: .assistant))
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}
