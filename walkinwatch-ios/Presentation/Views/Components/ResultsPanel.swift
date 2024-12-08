//
//  ResultsPanel.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-27.
//

import SwiftUI
import MapKit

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
          selectedClinic = nil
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
    .onChange(of: selectedClinic) { clinic in
      if clinic != nil {
        withAnimation(.spring()) {
          height = geometry.size.height * 0.79
        }
      }
    }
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
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        Spacer()
        Button {
          print("Close button tapped")
          selectedClinic = nil
          showingFilters = false
        } label: {
          Image(systemName: "xmark.circle.fill")
            .font(.title2)
            .foregroundColor(.gray)
        }
        .buttonStyle(BorderlessButtonStyle())
        .contentShape(Rectangle())
      }
      .padding(.horizontal)
      
      ScrollView {
        VStack(alignment: .leading, spacing: 12) {
          AsyncImage(url: URL(string: clinic.imageURL ?? "")) { image in
            image
              .resizable()
              .aspectRatio(contentMode: .fill)
          } placeholder: {
            Color.gray.opacity(0.2)
          }
          .frame(height: 160)
          .clipped()
          
          VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
              Text(clinic.name)
                .font(.title3)
                .bold()
              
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
            }
            
            VStack(alignment: .leading, spacing: 8) {
              InfoRow(icon: "clock.fill", title: "Wait Time", value: clinic.waitTime)
              InfoRow(icon: "location.fill", title: "Distance", value: clinic.distance)
              InfoRow(icon: "map.fill", title: "Address", value: clinic.address)
              InfoRow(icon: "phone.fill", title: "Phone", value: clinic.phoneNumber)
            }
            
            Text("Services")
              .font(.headline)
              .padding(.top, 8)
            
            FlowLayout(spacing: 6) {
              ForEach(clinic.services, id: \.self) { service in
                Text(service)
                  .font(.caption)
                  .padding(.horizontal, 10)
                  .padding(.vertical, 4)
                  .background(Color.blue.opacity(0.1))
                  .foregroundColor(.blue)
                  .cornerRadius(12)
              }
            }
            
            VStack(spacing: 12) {
              Button(action: {
                // TODO: Implement booking logic
                print("Book appointment tapped")
              }) {
                Label("Book Appointment", systemImage: "calendar.badge.plus")
                  .frame(maxWidth: .infinity)
              }
              .buttonStyle(.borderedProminent)
              .tint(.blue)

              HStack(spacing: 12) {
                Button(action: {
                  let destination = MKMapItem(placemark: MKPlacemark(coordinate: clinic.coordinate))
                  destination.name = clinic.name
                  destination.openInMaps(launchOptions: [
                    MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving
                  ])
                }) {
                  Label("Get Directions", systemImage: "location.fill")
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                
                Button(action: {
                  let phoneNumber = clinic.phoneNumber.replacingOccurrences(of: " ", with: "")
                  guard let url = URL(string: "tel://\(phoneNumber)") else { return }
                  UIApplication.shared.open(url)
                }) {
                  Label("Call", systemImage: "phone.fill")
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
              }
            }
            .padding(.top, 8)
          }
          .padding(.horizontal)
        }
        .padding(.bottom, 40)
      }
    }
  }
  
  private struct InfoRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
      HStack {
        Image(systemName: icon)
          .foregroundColor(.blue)
          .frame(width: 24)
        Text(title + ":")
          .foregroundColor(.gray)
        if title == "Phone" {
          CopyableText(value: value, copyMessage: "Phone number copied!")
        } else if title == "Address" {
          CopyableText(value: value, copyMessage: "Address copied!")
        } else {
          Text(value)
            .bold()
        }
      }
    }
  }
  
  private struct CopyableText: View {
    let value: String
    let copyMessage: String
    @State private var showCopiedNotification = false
    
    var body: some View {
      Text(value)
        .bold()
        .onTapGesture {
          UIPasteboard.general.string = value
          showCopiedNotification = true
          DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            showCopiedNotification = false
          }
        }
        .overlay(
          GeometryReader { geometry in
            Text(copyMessage)
              .font(.caption)
              .padding(8)
              .frame(width: geometry.size.width + 32)
              .background(Color.black.opacity(0.75))
              .foregroundColor(.white)
              .cornerRadius(8)
              .opacity(showCopiedNotification ? 1 : 0)
              .animation(.easeInOut, value: showCopiedNotification)
              .position(x: geometry.size.width/2, y: -30)
          }
        )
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
          height = min(max(newHeight, 100), geometry.size.height * 0.93)
          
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
