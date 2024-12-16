//
//  TimeSlot.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import SwiftUI

struct TimeSlot: Identifiable, Equatable {
    let id = UUID()
    let time: String
    let isAvailable: Bool?
}
