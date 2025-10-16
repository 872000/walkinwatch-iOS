//
//  TimeSlot.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import SwiftUI

struct TimeSlot: Identifiable, Equatable {
  let startDate: Date
  let displayTime: String
  let isAvailable: Bool

  var id: Date { startDate }

  static func == (lhs: TimeSlot, rhs: TimeSlot) -> Bool {
    lhs.startDate == rhs.startDate &&
    lhs.displayTime == rhs.displayTime &&
    lhs.isAvailable == rhs.isAvailable
  }
}
