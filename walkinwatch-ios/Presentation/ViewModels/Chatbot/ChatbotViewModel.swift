//
//  ChatbotViewModel.swift
//  walkinwatch-ios
//
//  Created by Eli Munoz on 2025-10-08.
//
import Foundation
import SwiftUI
import CoreLocation

//ToDo: Organize the view model by splitting booking logic and chat logic into separate, focused components rather than combining all functionality in one class.

@MainActor
class ChatbotViewModel: ObservableObject {
    
    //Chat States
    @Published var messages: [ChatMessage] = []
    @Published var showOptions = false
    @Published var isTyping = false
    
    //Button Menu options
    @Published var options: [ChatOption] = [
        .init(title: "Book an Appointment", profile: "chatbot_booking", requiresClinic: true),
        .init(title: "Clinic Information", profile: "chatbot_info", requiresClinic: false),
        .init(title: "FAQ", profile: "chatbot_faq", requiresClinic: false)
    ]
    
    //Needed when booking (temporary)
    @Published private var bookingOptions: [ChatOption] = []
    var currentOptions: [ChatOption] {
        bookingOptions.isEmpty ? options : bookingOptions
    }
    
    //Booking (Appointment) States
    private var bookingSelectedClinic: Clinic?
    private var bookingSelectedDate: Date?
    private var bookingSelectedTimeSlot: AvailableTimeSlot?
    
    //Other View Models
    var contentViewModel: ContentViewModel!
    var appointmentsViewModel: AppointmentsViewModel!
    
    //When the Chatbot app appears
    func onAppear() {
        guard messages.isEmpty else { return }
        Task {
            await sendAssistantMessage("👋 Welcome to Walkin Watch Chatbot! Please wait while our bot loads.")
            await loadInitialGreeting()
        }
    }
    
    //When the Chatobot app exits
    func onExit() async {
        await sendAssistantMessage("I hope I helped out! 😊 See you next time.")
    }

    
    // The initial greeting (First connection to the LLM)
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
    
    //Based off what the user wants, (button they selected)
    func optionSelected(_ option: ChatOption) {
        Task {
            showOptions = false
            messages.append(ChatMessage(text: option.title, role: .user))
            
            switch option.profile {
            case "chatbot_booking":
                await startBookingFlow()
            case "chatbot_info":
                await startClinicInfoFlow()
            case "clinic_info_option":
                await userSelectedClinicForInfo(name: option.title)
            case "clinic_option":
                await userSelectedClinicForBooking(name: option.title)
            case "date_option":
                await userSelectedDateForBooking(option.title)
            case "time_option":
                await userSelectedTimeForBooking(option.title)
            default:
                await sendGenericChatResponse(for: option)
            }
        }
    }
    
    private func sendGenericChatResponse(for option: ChatOption) async {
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
    
    //APPOINTMENT BOOKING FLOW start:
    private func startBookingFlow() async {
        guard contentViewModel != nil else {
            await sendAssistantMessage("Booking not available. Missing ContentViewModel.")
            showOptions = true
            return
        }

        guard AuthViewModel.shared.currentUser != nil else {
            await sendAssistantMessage("Please sign in from the Account tab before booking an appointment.")
            bookingOptions = []
            showOptions = true
            return
        }

        await sendAssistantMessage("Let's book your appointment!")
        await selectBookingClinic()
    }

    private func selectBookingClinic() async {
        let clinics = contentViewModel?.clinics ?? []
        guard !clinics.isEmpty else {
            await sendAssistantMessage("No clinics available.")
            bookingOptions = []
            showOptions = true
            return
        }
        
        bookingOptions = clinics.map { clinic in
            ChatOption(title: clinic.name, profile: "clinic_option", requiresClinic: true)
        }
        
        await sendAssistantMessage("Please select a clinic:")
        showOptions = true
    }
    
    //Appointment booking Step 1: Selecting clinic for booking
    func userSelectedClinicForBooking(name: String) async {
        guard let clinic = contentViewModel.clinics.first(where: { $0.name.lowercased() == name.lowercased() }) else {
            await sendAssistantMessage("Invalid clinic. Try again.")
            await selectBookingClinic()
            return
        }
        
        // User chat bubble for them to show their choice
        messages.append(ChatMessage(text: clinic.name, role: .user))
        
        bookingSelectedClinic = clinic
        bookingOptions = []
        await sendAssistantMessage("You selected \(clinic.name). Please pick a date from the next 7 days.")
        
        bookingOptions = (0..<7).compactMap { offset in
            if let date = Calendar.current.date(byAdding: .day, value: offset, to: Date()) {
                return ChatOption(title: formatDate(date), profile: "date_option", requiresClinic: true)
            }
            return nil
        }
        
        showOptions = true
    }
    
    //Appointment booking Step 2: Selecting date for booking
    func userSelectedDateForBooking(_ title: String) async {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        guard let selectedDate = formatter.date(from: title) else {
            await sendAssistantMessage("Invalid date. Try again.")
            return
        }
        
        messages.append(ChatMessage(text: title, role: .user))
        
        bookingSelectedDate = selectedDate
        bookingOptions = []
        await sendAssistantMessage("Great! Now choose a time slot.")
        await selectBookingTimeSlot()
    }
    
    //Appointment booking Step 3: Selecting booking time slot
    private func selectBookingTimeSlot() async {
        guard let clinic = bookingSelectedClinic,
              let date = bookingSelectedDate else { return }
        
        let slots = clinic.availableTimeSlots?.filter {
            Calendar.current.isDate($0.date, inSameDayAs: date) && $0.isAvailable
        } ?? []
        
        if slots.isEmpty {
            await sendAssistantMessage("No available time slots for this date. Please select another date.")
            await selectBookingClinic()
            return
        }
        
        bookingOptions = slots.map { ChatOption(title: $0.time, profile: "time_option", requiresClinic: true) }
        showOptions = true
    }
    
    func userSelectedTimeForBooking(_ title: String) async {
        guard let clinic = bookingSelectedClinic else { return }
        guard let slot = clinic.availableTimeSlots?.first(where: { $0.time == title && $0.isAvailable }) else {
            await sendAssistantMessage("Selected time slot is no longer available.")
            return
        }
        
        messages.append(ChatMessage(text: slot.time, role: .user))
        bookingSelectedTimeSlot = slot
        bookingOptions = []
        await bookAppointment()
    }
    
    //To connect with the booking appointment API
    private func bookAppointment() async {
        guard let clinic = bookingSelectedClinic,
              let date = bookingSelectedDate,
              let slot = bookingSelectedTimeSlot else {
            await sendAssistantMessage("❌ Booking failed: Missing booking information.")
            return
        }

        guard let appointmentsVM = appointmentsViewModel else {
            await sendAssistantMessage("❌ Unable to book appointment. Missing AppointmentsViewModel.")
            return
        }
        
        await sendAssistantMessage("Booking your appointment at \(clinic.name) on \(formatDate(slot.date)) at \(slot.time)...")
        
        do {
            let success = try await AppointmentService.shared.bookAppointment(
                clinicId: clinic.id,
                startTime: slot.date
            )
            if success {
                await appointmentsVM.forceRefresh()
                await sendAssistantMessage("✅ Appointment booked successfully!")
            } else {
                await sendAssistantMessage("❌ Booking failed.")
            }
        } catch AppointmentError.authenticationRequired {
            await sendAssistantMessage("Please sign in to book appointments.")
        } catch {
            await sendAssistantMessage("❌ Booking failed: \(error.localizedDescription)")
        }
        
        // Reset booking state
        bookingSelectedClinic = nil
        bookingSelectedDate = nil
        bookingSelectedTimeSlot = nil
        bookingOptions = []
        showOptions = true
    }
    
    //CLINIC FLOW START:
    private func startClinicInfoFlow() async {
        let clinics = contentViewModel?.clinics ?? []
        guard !clinics.isEmpty else {
            await sendAssistantMessage("No clinics available.")
            return
        }

        bookingOptions = clinics.map { clinic in
            ChatOption(title: clinic.name, profile: "clinic_info_option", requiresClinic: false)
        }

        await sendAssistantMessage("Please select a clinic to view its information:")
        showOptions = true
    }

    //Show clinic information
    func userSelectedClinicForInfo(name: String) async {
        
        messages.append(ChatMessage(text: name, role: .user))
        
        guard let clinic = contentViewModel?.clinics.first(where: { $0.name.lowercased() == name.lowercased() }) else {
            await sendAssistantMessage("Invalid clinic. Try again.")
            await startClinicInfoFlow()
            return
        }

        let infoText = """
        🏥 \(clinic.name)
        Address: \(clinic.address)
        Phone: \(clinic.phoneNumber)
        Rating: \(clinic.rating) (\(clinic.numberOfRatings) reviews)
        Distance: \(clinic.distance)
        Wait time: \(clinic.waitTime)
        Open now: \(clinic.isOpen ? "Yes" : "No")
        Services: \(clinic.services.joined(separator: ", "))
        """
        await sendAssistantMessage(infoText)
        bookingOptions = []
        showOptions = true
    }
    
    //Helpers:
    private func sendAssistantMessage(_ text: String) async {
        messages.append(ChatMessage(text: text, role: .assistant))
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}
