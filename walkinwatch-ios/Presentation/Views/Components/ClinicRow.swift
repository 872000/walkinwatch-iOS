//
//  ClinicRow.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-23.
//

import SwiftUI

struct ClinicRow: View {
  let clinic: Clinic
  
  var body: some View {
    HStack {
      Image(systemName: "building.2")
        .resizable()
        .frame(width: 50, height: 50)
      
      VStack(alignment: .leading) {
        Text(clinic.name)
          .font(.headline)
        Text("Wait Time: \(clinic.waitTime)")
          .font(.subheadline)
      }
      
      Spacer()
      
      Text(clinic.distance)
        .font(.caption)
    }
  }
}
