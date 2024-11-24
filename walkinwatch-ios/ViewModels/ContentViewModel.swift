//
//  ContentViewModel.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-23.
//

import Foundation

class ContentViewModel: ObservableObject {
  @Published var clinics: [Clinic] = []
  
  init() {
    WebSocketManager.shared.clinicsUpdateHandler = { [weak self] newClinics in
      DispatchQueue.main.async {
        self?.clinics = newClinics
      }
    }
  }
}
