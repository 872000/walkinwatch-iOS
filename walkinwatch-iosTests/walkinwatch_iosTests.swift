//
//  walkinwatch_iosTests.swift
//  walkinwatch-iosTests
//
//  Created by Marcin Koziel on 2024-11-21.
//

import Testing
import CoreLocation
@testable import walkinwatch_ios

struct walkinwatch_iosTests {

    @Test func example() async throws {
        // Write your test here and use APIs like `#expect(...)` to check expected conditions.
    }

    @Test func bookingSuccessDetailsFactoryBuildsCalendarMetadata() throws {
        let timezoneIdentifier = "America/Los_Angeles"
        let timezone = try #require(TimeZone(identifier: timezoneIdentifier))

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timezone

        let startComponents = DateComponents(
            timeZone: timezone,
            year: 2025,
            month: 1,
            day: 15,
            hour: 9,
            minute: 30
        )

        let startDate = try #require(calendar.date(from: startComponents))

        let appointmentDate = calendar.startOfDay(for: startDate)
        let expectedEnd = try #require(
            calendar.date(byAdding: .minute, value: Config.Appointments.defaultDurationMinutes, to: startDate)
        )

        let clinic = Clinic(
            id: "clinic-123",
            name: "Downtown Clinic",
            waitTime: "15 min",
            distance: "0.5 mi",
            timezone: timezoneIdentifier,
            coordinate: CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194),
            rating: 4.7,
            numberOfRatings: 128,
            imageURL: nil,
            address: "123 Market St, San Francisco, CA",
            isOpen: true,
            services: ["Primary Care"],
            phoneNumber: "123-456-7890",
            availableTimeSlots: nil,
            bookingHorizonDays: 30
        )

        let slot = TimeSlot(
            startDate: startDate,
            displayTime: "9:30 AM",
            isAvailable: true
        )

        let details = BookingSuccessDetailsFactory.makeDetails(
            for: clinic,
            slot: slot,
            appointmentDate: appointmentDate
        )

        #expect(details.startDate == startDate)
        #expect(details.endDate == expectedEnd)
        #expect(details.timezoneIdentifier == timezoneIdentifier)
        #expect(details.clinicName == clinic.name)
        #expect(details.clinicAddress == clinic.address)
    }

    @Test func appointmentErrorMessagesAreUserFriendly() {
        #expect(AppointmentError.authenticationRequired.localizedDescription == "Your session expired. Please sign in again.")
        #expect(AppointmentError.bookingFailed("Custom failure").localizedDescription == "Custom failure")
        #expect(AppointmentError.networkError(URLError(.notConnectedToInternet)).localizedDescription == "We couldn't reach the server. Check your connection and try again.")
    }

}
