//
//  ClinicDetailsView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import SwiftUI

struct ClinicDetailsView: View {
  let clinic: Clinic
  
  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      Label("Clinic Information", systemImage: "building.2")
        .font(.headline)
        .foregroundColor(.secondary)
      
      VStack(alignment: .leading, spacing: 12) {
        Text(clinic.name)
          .font(.title3)
          .fontWeight(.semibold)
        
        Label {
          Text(clinic.phoneNumber)
            .foregroundColor(.primary)
        } icon: {
          Image(systemName: "phone.fill")
            .foregroundColor(.secondary)
        }
        
        Label(clinic.address, systemImage: "location")
          .font(.subheadline)
          .foregroundColor(.secondary)
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(24)
    .background(
      RoundedRectangle(cornerRadius: 20)
        .fill(.ultraThinMaterial)
    )
    .overlay(
      RoundedRectangle(cornerRadius: 20)
        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
    )
  }
}