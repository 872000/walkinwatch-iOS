//
//  FilterTypes.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-27.
//

import Foundation

enum WaitTimeFilter: String, CaseIterable {
  case all = "All"
  case lessThan30 = "< 30 mins"
  case lessThan60 = "< 1 hour"
  case moreThan60 = "> 1 hour"
}

enum DistanceFilter: String, CaseIterable {
  case all = "All"
  case lessThan5 = "< 5 km"
  case lessThan10 = "< 10 km"
  case lessThan20 = "< 20 km"
}

enum SortOption: String, CaseIterable {
  case waitTime = "Wait Time"
  case distance = "Distance"
  case name = "Name"
}
