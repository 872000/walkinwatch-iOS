//
//  SingleClinicMarker.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-27.
//

import SwiftUI
import MapKit

struct SingleClinicMarker: View {
  let clinic: Clinic
  let isSelected: Bool
  let allClinics: [Clinic]
  
  private var formattedWaitTime: String {
    let time = clinic.waitTime
    if time.contains("hour") {
      let components = time.components(separatedBy: CharacterSet.decimalDigits.inverted)
        .filter { !$0.isEmpty }
      if components.count > 1 {
        return "\(components[0])h \(components[1])m"
      }
      return "\(components[0])h"
    }
    return time.replacingOccurrences(of: " min", with: "m")
  }
  
  private var waitTimeColor: Color {
    let currentMinutes = extractWaitMinutes(from: clinic.waitTime)
    
    // Get min and max wait times from all clinics
    let allMinutes = allClinics.map { extractWaitMinutes(from: $0.waitTime) }
    let minWait = allMinutes.min() ?? 0
    let maxWait = allMinutes.max() ?? 0
    
    // Prevent division by zero
    guard maxWait > minWait else {
      return Color(red: 34/255, green: 197/255, blue: 94/255) // Default to green if all times are equal
    }
    
    // Calculate the percentage between min and max
    let percentage = Double(currentMinutes - minWait) / Double(maxWait - minWait)
    
    // Define color stops for our gradient
    let colors = [
      (r: 34.0/255.0, g: 197.0/255.0, b: 94.0/255.0),   // Green
      (r: 250.0/255.0, g: 204.0/255.0, b: 21.0/255.0),   // Yellow
      (r: 249.0/255.0, g: 115.0/255.0, b: 22.0/255.0),   // Orange
      (r: 239.0/255.0, g: 68.0/255.0, b: 68.0/255.0),    // Red
    ]
    
    // Find the appropriate color segment
    let segment = min(Int(percentage * 3), 2)
    let segmentPercentage = (percentage * 3) - Double(segment)
    
    // Interpolate between the two closest colors
    return Color(
      red: lerp(start: colors[segment].r, end: colors[segment + 1].r, percentage: segmentPercentage),
      green: lerp(start: colors[segment].g, end: colors[segment + 1].g, percentage: segmentPercentage),
      blue: lerp(start: colors[segment].b, end: colors[segment + 1].b, percentage: segmentPercentage)
    )
  }
  
  private func lerp(start: Double, end: Double, percentage: Double) -> Double {
    return start + (end - start) * percentage
  }
  
  private func extractWaitMinutes(from waitTime: String) -> Int {
    let components = waitTime.components(separatedBy: CharacterSet.decimalDigits.inverted)
    let numbers = components.compactMap { Int($0) }
    if waitTime.contains("hour") {
      return (numbers[0] * 60) + (numbers.count > 1 ? numbers[1] : 0)
    }
    return numbers.first ?? 0
  }
  
  var body: some View {
    VStack(spacing: 4) {
      if isSelected {
        Text(clinic.name)
          .font(.system(size: 16))
          .fontWeight(.semibold)
          .foregroundColor(.black)
          .padding(.horizontal, 12)
          .padding(.vertical, 6)
          .background(
            RoundedRectangle(cornerRadius: 8)
              .fill(Color.white)
              .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
          )
      }
      
      GeometryReader { geometry in
        let textSize = formattedWaitTime.size(withAttributes: [
          .font: UIFont.systemFont(ofSize: 14, weight: .bold)
        ])
        let padding: CGFloat = 10
        let diameter = max(36, textSize.width + padding)
        
        ZStack {
          // Outer circle (background)
          Circle()
            .fill(Color.white)
            .frame(width: diameter + 3, height: diameter + 3)
            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
          
          // Inner circle (color)
          Circle()
            .fill(waitTimeColor)
            .frame(width: diameter, height: diameter)
          
          // Wait time label
          Text(formattedWaitTime)
            .font(.system(size: 14, weight: .bold))
            .foregroundColor(.white)
            .scaleEffect(isSelected ? 1.15 : 1)
        }
        .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
      }
      .frame(width: 100, height: 100)
    }
  }
}
