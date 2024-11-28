//
//  LoadingView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-28.
//

import SwiftUI

struct LoadingView: View {
  var body: some View {
    VStack(spacing: 20) {
      ProgressView()
        .scaleEffect(1.5)
      Text("Connecting to server...")
        .foregroundColor(.secondary)
    }
  }
}
