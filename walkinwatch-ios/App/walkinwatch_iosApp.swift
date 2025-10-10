//
//  walkinwatch_iosApp.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-21.
//

import SwiftUI

@main
struct walkinwatch_iosApp: App {
  private let webSocketManager = WebSocketManager.shared
  @StateObject private var authViewModel = AuthViewModel.shared
  
  var body: some Scene {
    WindowGroup {
        ChatbotView()
//      ContentView()
//        .environmentObject(authViewModel)
    }
  }
}
