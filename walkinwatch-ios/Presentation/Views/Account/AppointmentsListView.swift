//
//  AppointmentsListView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import SwiftUI

struct AppointmentsListView: View {
  @EnvironmentObject private var viewModel: AppointmentsViewModel
  
  var body: some View {
    ScrollView {
      Group {
        if viewModel.isLoading {
          AppointmentsLoadingView()
        } else if let appointments = viewModel.appointments {
          if appointments.isEmpty {
            EmptyAppointmentsView()
          } else {
            VStack(alignment: .leading) {
              Text("Appointments")
                .font(.title2)
                .fontWeight(.bold)
                .padding(.horizontal)
                .padding(.top)
              
              LazyVStack(spacing: 16) {
                ForEach(appointments.sorted { $0.date > $1.date }) { appointment in
                  AppointmentCard(appointment: appointment)
                    .padding(.horizontal)
                }
              }
              .padding(.vertical)
            }
          }
        } else if let error = viewModel.error {
          ErrorView(message: error)
        }
      }
    }
    .navigationBarTitleDisplayMode(.inline)
    .task {
      await viewModel.forceRefresh()
    }
    .refreshable {
      await viewModel.forceRefresh()
    }
  }
}