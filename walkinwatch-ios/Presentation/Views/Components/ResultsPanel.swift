//
//  ResultsPanel.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-27.
//

import SwiftUI

struct ResultsPanel: View {
  @Binding var height: CGFloat
  @Binding var showingPanel: Bool
  @Binding var draggedOffset: CGFloat
  @Binding var selectedClinic: Clinic?
  @Binding var showingFilters: Bool
  @Binding var isSearchActive: Bool
  @State private var previousHeight: CGFloat = 300
  @State private var selectedWaitTime: WaitTimeFilter = .all
  @State private var selectedDistance: DistanceFilter = .all
  @State private var selectedSort: SortOption = .waitTime
  
  @EnvironmentObject var viewModel: ContentViewModel
  
  let clinics: [Clinic]
  let onClinicSelected: (Clinic) -> Void
  
  private var filteredClinics: [Clinic] {
    viewModel.filteredClinics
  }
  
  var body: some View {
    GeometryReader { geometry in
      VStack(spacing: 0) {
        Spacer()
        PanelContent(geometry: geometry)
      }
      .edgesIgnoringSafeArea(.bottom)
      .onChange(of: isSearchActive) { newValue in
        if newValue {
          showingFilters = false
        }
      }
    }
  }
  
  private func PanelContent(geometry: GeometryProxy) -> some View {
    let panelHeight = height + draggedOffset
    
    return VStack {
      if !isSearchActive {
        Handle()
      }
      
      PanelMainContent()
    }
    .frame(height: panelHeight)
    .background(Color.white)
    .cornerRadius(20, corners: [.topLeft, .topRight])
    .offset(y: showingPanel ? 0 : geometry.size.height - 40)
    .gesture(createDragGesture(geometry: geometry))
  }
  
  @ViewBuilder
  private func PanelMainContent() -> some View {
    if showingFilters {
      FilterView()
    } else if let clinic = selectedClinic {
      ClinicDetailView(clinic: clinic)
    } else {
      ClinicListView()
    }
  }
  
  private func FilterView() -> some View {
    VStack(spacing: 20) {
      FilterHeader()
      FilterSections()
      Divider()
      FilteredClinicList()
    }
  }
  
  private func FilterSections() -> some View {
    VStack(spacing: 20) {
      SortingSection()
      WaitTimeFilterSection()
      DistanceFilterSection()
    }
  }
  
  private func FilterHeader() -> some View {
    HStack {
      Text("Filters")
        .font(.title2)
        .bold()
      Spacer()
      Button(action: { showingFilters = false }) {
        Image(systemName: "xmark.circle.fill")
          .font(.title2)
          .foregroundColor(.gray)
      }
    }
    .padding()
  }
  
  private func SortingSection() -> some View {
    VStack(alignment: .leading, spacing: 10) {
      Text("Sort By")
        .font(.headline)
        .padding(.horizontal)
      ScrollView(.horizontal, showsIndicators: false) {
        HStack(spacing: 10) {
          ForEach(SortOption.allCases, id: \.self) { option in
            FilterChip(
              title: option.rawValue,
              isSelected: selectedSort == option
            ) {
              selectedSort = option
              viewModel.applySorting(by: option)
            }
          }
        }
        .padding(.horizontal)
      }
    }
  }
  
  private func WaitTimeFilterSection() -> some View {
    VStack(alignment: .leading, spacing: 10) {
      Text("Wait Time")
        .font(.headline)
        .padding(.horizontal)
      ScrollView(.horizontal, showsIndicators: false) {
        HStack(spacing: 10) {
          ForEach(WaitTimeFilter.allCases, id: \.self) { filter in
            FilterChip(
              title: filter.rawValue,
              isSelected: selectedWaitTime == filter
            ) {
              selectedWaitTime = filter
              viewModel.applyFilters(waitTime: filter, distance: selectedDistance)
            }
          }
        }
        .padding(.horizontal)
      }
    }
  }
  
  private func DistanceFilterSection() -> some View {
    VStack(alignment: .leading, spacing: 10) {
      Text("Distance")
        .font(.headline)
        .padding(.horizontal)
      ScrollView(.horizontal, showsIndicators: false) {
        HStack(spacing: 10) {
          ForEach(DistanceFilter.allCases, id: \.self) { filter in
            FilterChip(
              title: filter.rawValue,
              isSelected: selectedDistance == filter
            ) {
              selectedDistance = filter
              viewModel.applyFilters(waitTime: selectedWaitTime, distance: filter)
            }
          }
        }
        .padding(.horizontal)
      }
    }
  }
  
  private func FilteredClinicList() -> some View {
    List(filteredClinics) { clinic in
      ClinicRow(clinic: clinic)
        .onTapGesture {
          showingFilters = false
          onClinicSelected(clinic)
        }
    }
    .listStyle(PlainListStyle())
  }
  
  private func ClinicDetailView(clinic: Clinic) -> some View {
    VStack {
      HStack {
        Spacer()
        Button(action: { selectedClinic = nil }) {
          Image(systemName: "xmark.circle.fill")
            .font(.title2)
            .foregroundColor(.gray)
        }
      }
      .padding()
      
      Text(clinic.name)
        .font(.title2)
        .padding(.bottom)
      
      VStack(alignment: .leading, spacing: 12) {
        HStack {
          Image(systemName: "clock")
          Text("Wait Time: \(clinic.waitTime)")
        }
        HStack {
          Image(systemName: "location")
          Text("Distance: \(clinic.distance)")
        }
      }
      .padding()
      
      Spacer()
    }
  }
  
  private func ClinicListView() -> some View {
    VStack {
      Text("Nearby Clinics")
        .font(.headline)
        .padding()
      
      List(filteredClinics) { clinic in
        ClinicRow(clinic: clinic)
          .onTapGesture {
            onClinicSelected(clinic)
          }
      }
      .listStyle(PlainListStyle())
    }
  }
  
  private func createDragGesture(geometry: GeometryProxy) -> some Gesture {
    DragGesture()
      .onChanged { value in
        guard !isSearchActive else { return }
        
        withAnimation(.interactiveSpring()) {
          let translation = value.translation.height
          draggedOffset = translation
          
          let newHeight = previousHeight - translation
          height = min(max(newHeight, 100), geometry.size.height * 0.79)
          
          if height < geometry.size.height * 0.40 {
            showingFilters = false
          }
        }
      }
      .onEnded { value in
        guard !isSearchActive else { return }
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
          previousHeight = height
          draggedOffset = 0
          showingPanel = height > 150
          if !showingPanel {
            showingFilters = false
          }
        }
      }
  }
}

struct FilterChip: View {
  let title: String
  let isSelected: Bool
  let action: () -> Void
  
  var body: some View {
    Button(action: action) {
      Text(title)
        .font(.subheadline)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(isSelected ? Color.blue : Color.gray.opacity(0.1))
        .foregroundColor(isSelected ? .white : .primary)
        .cornerRadius(20)
    }
  }
}
