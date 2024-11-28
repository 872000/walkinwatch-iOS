//
//  StringExtensions.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-23.
//

import Foundation

extension String {
  func extractWaitMinutes() -> Int {
    let components = self.components(separatedBy: CharacterSet.decimalDigits.inverted)
    let numbers = components.compactMap { Int($0) }
    if self.contains("hour") {
      return (numbers[0] * 60) + (numbers.count > 1 ? numbers[1] : 0)
    }
    return numbers.first ?? 0
  }
  
  func extractDistance() -> Double {
    let components = self.components(separatedBy: " ")
    return Double(components[0]) ?? 0
  }
} 
