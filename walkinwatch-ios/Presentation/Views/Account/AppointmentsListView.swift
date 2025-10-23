//
//  AppointmentsListView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-09.
//

import SwiftUI

struct AppointmentsListView: View {
  @EnvironmentObject private var viewModel: AppointmentsViewModel
  @State private var sortOption: AppointmentSortOption = .date
  @State private var sortOrder: SortOrder = .ascending
  @State private var statusFilter: Set<AppointmentStatus> = [.scheduled]
  
  enum AppointmentSortOption {
    case date
    case created
    
    var text: String {
      switch self {
      case .date: return "Appointment Date"
      case .created: return "Created Date"
      }
    }
  }
  
  enum SortOrder {
    case ascending
    case descending
    
    var systemImage: String {
      switch self {
      case .ascending: return "chevron.up"
      case .descending: return "chevron.down"
      }
    }
    
    func orderText(for sortOption: AppointmentSortOption) -> String {
      switch (self, sortOption) {
      case (.ascending, .date):
        return "Earlier Dates First"
      case (.descending, .date):
        return "Later Dates First"
      case (.ascending, .created):
        return "Oldest First"
      case (.descending, .created):
        return "Newest First"
      }
    }
  }
  
  var body: some View {
    ScrollView {
      Group {
        if viewModel.isLoading {
          AppointmentsLoadingView()
        } else if let appointments = viewModel.appointments {
          if appointments.isEmpty {
            EmptyAppointmentsView()
          } else {
            VStack(alignment: .leading, spacing: 16) {
              HStack {
                Text("Appointments")
                  .font(.title2)
                  .fontWeight(.bold)
                
                Spacer()
                
                Menu {
                  Section("Filter Status") {
                    ForEach(AppointmentStatus.allCases, id: \.self) { status in
                      Button {
                        if statusFilter.contains(status) {
                          if statusFilter.count > 1 {
                            statusFilter.remove(status)
                          }
                        } else {
                          statusFilter.insert(status)
                        }
                      } label: {
                        HStack {
                          Label(status.displayText, systemImage: statusFilter.contains(status) ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(status.color)
                          Spacer()
                        }
                      }
                    }
                    
                    Divider()
                    
                    Button {
                      statusFilter = Set(AppointmentStatus.allCases)
                    } label: {
                      Label("Show All", systemImage: "arrow.clockwise")
                    }
                  }
                  
                  Section("Sort By") {
                    Button {
                      sortOption = .date
                    } label: {
                      HStack {
                        Label("Appointment Date", systemImage: "calendar")
                        Spacer()
                        if sortOption == .date {
                          Image(systemName: "checkmark")
                        }
                      }
                    }
                    
                    Button {
                      sortOption = .created
                    } label: {
                      HStack {
                        Label("Created Date", systemImage: "clock")
                        Spacer()
                        if sortOption == .created {
                          Image(systemName: "checkmark")
                        }
                      }
                    }
                  }
                  
                  Section("Order") {
                    Button {
                      sortOrder = .ascending
                    } label: {
                      HStack {
                        Label(SortOrder.ascending.orderText(for: sortOption), 
                              systemImage: "chevron.up")
                        Spacer()
                        if sortOrder == .ascending {
                          Image(systemName: "checkmark")
                        }
                      }
                    }
                    
                    Button {
                      sortOrder = .descending
                    } label: {
                      HStack {
                        Label(SortOrder.descending.orderText(for: sortOption), 
                              systemImage: "chevron.down")
                        Spacer()
                        if sortOrder == .descending {
                          Image(systemName: "checkmark")
                        }
                      }
                    }
                  }
                } label: {
                  HStack(spacing: 8) {
                    Image(systemName: "line.3.horizontal.decrease.circle")
                      .symbolRenderingMode(.hierarchical)
                    if statusFilter.count < AppointmentStatus.allCases.count {
                      Text("\(AppointmentStatus.allCases.count - statusFilter.count)")
                        .font(.caption2)
                        .padding(4)
                        .background(Color.teal)
                        .foregroundColor(.white)
                        .clipShape(Circle())
                    }
                  }
                  .foregroundStyle(.teal)
                  .font(.system(size: 22))
                  .padding(8)
                  .background(Color(.systemGray6))
                  .clipShape(Capsule())
                }
              }
              .padding(.horizontal)
              
              let filteredAppointments = sortedAppointments(appointments)
              
              if filteredAppointments.isEmpty {
                FilteredAppointmentsEmptyView(
                  hasActiveFilters: statusFilter.count < AppointmentStatus.allCases.count,
                  onResetFilters: {
                    withAnimation {
                      statusFilter = Set(AppointmentStatus.allCases)
                    }
                  }
                )
              } else {
                LazyVStack(spacing: 16) {
                  ForEach(filteredAppointments) { appointment in
                    AppointmentCard(appointment: appointment)
                      .padding(.horizontal)
                  }
                }
              }
            }
            .padding(.vertical)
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
  
  private func sortedAppointments(_ appointments: [Appointment]) -> [Appointment] {
    let filtered = appointments.filter { statusFilter.contains($0.status) }
    let isAscending = sortOrder == .ascending

    return filtered.sorted(by: { first, second in
      switch sortOption {
      case .date:
        return isAscending ? first.startTime < second.startTime : first.startTime > second.startTime
      case .created:
        return isAscending ? first.createdAt < second.createdAt : first.createdAt > second.createdAt
      }
    })
  }
}
