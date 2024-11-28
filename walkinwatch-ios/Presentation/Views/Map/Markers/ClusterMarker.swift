//
//  ClusterMarker.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-27.
//

import SwiftUI

struct ClusterMarker: View {
  let count: Int
  
  var body: some View {
    ZStack {
      // Outer circle (background)
      Circle()
        .fill(Color.white)
        .frame(width: 43, height: 43)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
      
      // Inner circle (color)
      Circle()
        .fill(Color.blue.opacity(0.8))
        .frame(width: 40, height: 40)
      
      Text("\(count)+")
        .foregroundColor(.white)
        .font(.system(size: 14, weight: .bold))
    }
  }
}
