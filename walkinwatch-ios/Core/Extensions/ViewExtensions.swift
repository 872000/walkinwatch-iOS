//
//  ViewExtensions.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-23.
//

import SwiftUI

extension View {
  func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
    clipShape(RoundedCorner(radius: radius, corners: corners))
  }
}

extension String {
  func size(withAttributes attributes: [NSAttributedString.Key: Any]) -> CGSize {
    return (self as NSString).size(withAttributes: attributes)
  }
}

struct RoundedCorner: Shape {
  var radius: CGFloat = .infinity
  var corners: UIRectCorner = .allCorners
  
  func path(in rect: CGRect) -> Path {
    let path = UIBezierPath(roundedRect: rect,
                            byRoundingCorners: corners,
                            cornerRadii: CGSize(width: radius, height: radius))
    return Path(path.cgPath)
  }
} 
