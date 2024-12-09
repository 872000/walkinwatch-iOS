//
//  ClinicRow.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-23.
//

import SwiftUI

struct ClinicRow: View {
  let clinic: Clinic
  private let primaryColor = Color.teal
  
  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      HStack(alignment: .top) {
        AsyncImage(url: URL(string: clinic.imageURL ?? "")) { image in
          image
            .resizable()
            .aspectRatio(contentMode: .fill)
        } placeholder: {
          Image(systemName: "building.2")
            .resizable()
        }
        .frame(width: 80, height: 80)
        .cornerRadius(8)
        
        VStack(alignment: .leading, spacing: 4) {
          Text(clinic.name)
            .font(.headline)
          
          HStack {
            ForEach(0..<5) { index in
              Image(systemName: index < Int(clinic.rating) ? "star.fill" : "star")
                .foregroundColor(.yellow)
                .font(.caption)
            }
            Text("(\(clinic.numberOfRatings))")
              .font(.caption)
              .foregroundColor(.gray)
          }
          
          HStack {
            Circle()
              .fill(clinic.isOpen ? Color.green : Color.red)
              .frame(width: 8, height: 8)
            Text(clinic.isOpen ? "Open" : "Closed")
              .font(.caption)
              .foregroundColor(.gray)
            Text("•")
              .foregroundColor(.gray)
            HStack(spacing: 4) {
              Image(systemName: "clock")
                .foregroundColor(primaryColor)
              Text(clinic.waitTime)
            }
            .font(.caption)
          }
        }
        
        Spacer()
        
        Text(clinic.distance)
          .font(.caption)
          .foregroundColor(.gray)
      }
      
      ScrollView(.horizontal, showsIndicators: false) {
        HStack {
          ForEach(clinic.services, id: \.self) { service in
            Text(service)
              .font(.caption)
              .padding(.horizontal, 8)
              .padding(.vertical, 4)
              .background(primaryColor.opacity(0.1))
              .foregroundColor(primaryColor)
              .cornerRadius(12)
          }
        }
      }
    }
    .padding(.vertical, 8)
  }
}
