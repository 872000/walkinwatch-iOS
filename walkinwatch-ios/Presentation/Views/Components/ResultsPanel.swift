//
//  ResultsPanel.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-27.
//

import SwiftUI
import MapKit

struct ResultsPanel: View {
  private static let scrollHintDefaultsKey = "ResultsPanelScrollHintDismissed"
  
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
  @State private var showBookingView = false
  @State private var showScrollHint = false
  @State private var hasSeenScrollHint = UserDefaults.standard.bool(forKey: ResultsPanel.scrollHintDefaultsKey)
  
  @EnvironmentObject var viewModel: ContentViewModel
  
  let clinics: [Clinic]
  let searchQuery: String
  let onClinicSelected: (Clinic) -> Void
  
  private var filteredClinics: [Clinic] {
    viewModel.filteredClinics
  }
  
  private let primaryColor = Color.teal
  
  var body: some View {
    GeometryReader { geometry in
      VStack(spacing: 0) {
        Spacer()
        PanelContent(geometry: geometry)
      }
      .edgesIgnoringSafeArea(isSearchActive ? [.top, .bottom] : [.bottom])
      .onChange(of: isSearchActive) { newValue in
        if newValue {
          showingFilters = true
          selectedClinic = nil
          draggedOffset = 0
        } else {
          showingFilters = false
        }
      }
    }
    .onAppear {
      evaluateScrollHintVisibility()
    }
    .onChange(of: viewModel.filteredClinics) { _ in
      evaluateScrollHintVisibility()
    }
  }
  
  private func PanelContent(geometry: GeometryProxy) -> some View {
    let panelTopInset = isSearchActive ? SearchBarLayout.panelGapWhenActive : 0
    let maxHeight = max(geometry.size.height - panelTopInset, 0)
    let panelHeight = min(max(height + draggedOffset, 0), maxHeight)
    
    return VStack {
      if !isSearchActive {
        Handle()
      }
      
      PanelMainContent()
    }
    .frame(height: panelHeight)
    .background(Color.white)
    .cornerRadius(isSearchActive ? 0 : 20, corners: [.topLeft, .topRight])
    .offset(y: showingPanel ? panelTopInset : geometry.size.height - 40)
    .gesture(createDragGesture(geometry: geometry))
    .onChange(of: selectedClinic) { clinic in
      withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
        if clinic != nil {
          height = geometry.size.height * 0.79
          previousHeight = height
        }
      }
    }
    .onChange(of: showingFilters) { isShowing in
      withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
        guard isShowing else { return }
        if isSearchActive {
          let panelTopInset = SearchBarLayout.panelGapWhenActive
          height = geometry.size.height - panelTopInset
        } else {
          height = geometry.size.height * 0.79
        }
        previousHeight = height
      }
    }
  }
  
  @ViewBuilder
  private func PanelMainContent() -> some View {
    if showingFilters {
      FilterView()
        .transition(.asymmetric(
          insertion: .move(edge: .bottom).combined(with: .opacity),
          removal: .move(edge: .bottom).combined(with: .opacity)
        ))
    } else if let clinic = selectedClinic {
      ClinicDetailView(clinic: clinic)
        .transition(.asymmetric(
          insertion: .move(edge: .trailing).combined(with: .opacity),
          removal: .move(edge: .leading).combined(with: .opacity)
        ))
    } else {
      ClinicListView()
        .transition(.asymmetric(
          insertion: .move(edge: .leading).combined(with: .opacity),
          removal: .move(edge: .trailing).combined(with: .opacity)
        ))
    }
  }
  
  private func FilterView() -> some View {
    VStack(spacing: 20) {
      FilterSections()
      Divider()
      FilteredClinicList()
    }
    .padding(.top, isSearchActive ? 36 : 0)
  }
  
  private func FilterSections() -> some View {
    VStack(spacing: 20) {
      SortingSection()
      WaitTimeFilterSection()
      DistanceFilterSection()
    }
  }
  
  private func SortingSection() -> some View {
    VStack(alignment: .leading, spacing: 10) {
      Text("Sort By")
        .font(.system(size: 16, weight: .semibold))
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
        .font(.system(size: 16, weight: .semibold))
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
        .font(.system(size: 16, weight: .semibold))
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
    ZStack(alignment: .top) {
      ScrollViewReader { proxy in
        ScrollView {
          VStack(spacing: 24) {
            Color.clear
              .frame(height: 70)
            
            ClinicImageView(imageURL: clinic.imageURL)
            
            VStack(spacing: 20) {
              ClinicTitleSection(clinic: clinic)
              StatusSection(clinic: clinic)
              LocationSection(clinic: clinic)
              ServicesSection(services: clinic.services)
              
              BookAppointmentButton(showBookingView: $showBookingView)
                .padding(.top, 16)
                .id("bookingButton")
            }
            .padding(.horizontal)
          }
          .padding(.bottom, 24)
        }
      }
      
      DetailHeader(clinic: clinic, onClose: {
        selectedClinic = nil
        showingFilters = false
      })
      .zIndex(1)
    }
    .sheet(isPresented: $showBookingView) {
      AppointmentBookingView(clinic: clinic)
    }
  }
  
  private struct DetailHeader: View {
    let clinic: Clinic
    let onClose: () -> Void
    
    var body: some View {
      VStack(spacing: 0) {
        HStack(spacing: 16) {
          VStack(alignment: .leading, spacing: 6) {
            Text(clinic.name)
              .font(.system(.headline, design: .rounded))
              .fontWeight(.semibold)
              .lineLimit(1)
            
            StatusIndicator(isOpen: clinic.isOpen)
          }
          
          Spacer()
          
          CloseButton {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
              onClose()
            }
          }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
      }
      .background(GlassBackground())
    }
  }
  
  private struct StatusIndicator: View {
    let isOpen: Bool
    
    var body: some View {
      HStack(spacing: 8) {
        Circle()
          .fill(isOpen ? Color.green : Color.red)
          .frame(width: 6, height: 6)
          .shadow(color: isOpen ? .green.opacity(0.3) : .red.opacity(0.3),
                  radius: 2, x: 0, y: 1)
        
        Text(isOpen ? "Open" : "Closed")
          .font(.system(.subheadline, design: .rounded))
          .foregroundColor(.secondary)
      }
      .padding(.horizontal, 12)
      .padding(.vertical, 4)
      .background(
        Capsule()
          .fill(Color(isOpen ? .green : .red)
            .opacity(0.1))
      )
    }
  }
  
  private struct CloseButton: View {
    let action: () -> Void
    
    var body: some View {
      Button(action: action) {
        Image(systemName: "xmark")
          .font(.system(size: 14, weight: .semibold))
          .foregroundColor(.secondary)
          .padding(8)
          .background(
            Circle()
              .fill(Color.secondary.opacity(0.1))
          )
      }
    }
  }
  
  private struct VisualDivider: View {
    var body: some View {
      LinearGradient(
        colors: [
          Color.primary.opacity(0.05),
          Color.clear
        ],
        startPoint: .top,
        endPoint: .bottom
      )
      .frame(height: 12)
    }
  }
  
  private struct GlassBackground: View {
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
      ZStack {
        Color.clear
          .background(.ultraThinMaterial)
        
        Color(colorScheme == .dark ? .black : .white)
          .opacity(0.9)
      }
      .mask(Rectangle())
    }
  }
  
  private struct TranslucentBackground: View {
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
      Color.clear
        .background(.ultraThinMaterial)
        .overlay(
          Color(colorScheme == .dark ? .black : .white)
            .opacity(0.5)
        )
        .mask(Rectangle())
    }
  }
  
  private struct LocationSection: View {
    let clinic: Clinic
    
    var body: some View {
      Button {
        let destination = MKMapItem(placemark: MKPlacemark(coordinate: clinic.coordinate))
        destination.name = clinic.name
        destination.openInMaps(launchOptions: [
          MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving
        ])
      } label: {
        VStack(alignment: .leading, spacing: 12) {
          Label("Location", systemImage: "location.fill")
            .font(.headline)
            .foregroundColor(.secondary)
          
          HStack {
            Text(clinic.address)
              .font(.subheadline)
              .foregroundColor(.primary)
              .multilineTextAlignment(.leading)
            
            Spacer()
            
            Image(systemName: "arrow.triangle.turn.up.right.circle.fill")
              .foregroundColor(.blue)
              .font(.title3)
          }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
      }
    }
  }
  
  private struct BookAppointmentButton: View {
    @Binding var showBookingView: Bool
    
    var body: some View {
      Button(action: { showBookingView = true }) {
        HStack {
          Image(systemName: "calendar.badge.plus")
          Text("Book Appointment")
            .fontWeight(.semibold)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 54)
        .background(
          RoundedRectangle(cornerRadius: 16)
            .fill(Color.teal)
            .shadow(color: .teal.opacity(0.3), radius: 8, y: 4)
        )
        .foregroundColor(.white)
      }
    }
  }
  
  private struct StatusSection: View {
    let clinic: Clinic
    
    var body: some View {
      VStack(spacing: 16) {
        HStack(spacing: 24) {
          VStack(alignment: .leading, spacing: 8) {
            Label("Wait Time", systemImage: "clock.fill")
              .font(.subheadline)
              .foregroundColor(.secondary)
            Text(clinic.waitTime)
              .font(.headline)
          }
          
          VStack(alignment: .leading, spacing: 8) {
            Label("Distance", systemImage: "location.fill")
              .font(.subheadline)
              .foregroundColor(.secondary)
            Text(clinic.distance)
              .font(.headline)
          }
        }
        
        Divider()
        
        Button {
          guard let url = URL(string: "tel://\(clinic.phoneNumber.replacingOccurrences(of: " ", with: ""))") else { return }
          UIApplication.shared.open(url)
        } label: {
          HStack {
            Label("Phone", systemImage: "phone.fill")
              .font(.subheadline)
              .foregroundColor(.secondary)
            
            Spacer()
            
            Text(clinic.phoneNumber)
              .font(.headline)
              .foregroundColor(.primary)
            
            Image(systemName: "arrow.triangle.turn.up.right.circle.fill")
              .foregroundColor(.blue)
              .font(.title3)
          }
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(16)
      .background(Color.gray.opacity(0.1))
      .cornerRadius(12)
    }
  }
  
  private func ClinicListView() -> some View {
    Group {
      if filteredClinics.isEmpty {
        emptyClinicsPlaceholder()
      } else {
        ZStack(alignment: .bottom) {
          List(filteredClinics) { clinic in
            ClinicRow(clinic: clinic)
              .onTapGesture {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                  onClinicSelected(clinic)
                }
                hideScrollHint()
              }
              .transition(.scale.combined(with: .opacity))
          }
          .listStyle(PlainListStyle())
          
          if filteredClinics.count > 1 && showScrollHint {
            ScrollHintOverlay()
              .padding(.horizontal, 32)
              .padding(.bottom, 24)
              .allowsHitTesting(false)
              .transition(.opacity)
              .zIndex(1)
          }
        }
      }
    }
  }
  
  private func createDragGesture(geometry: GeometryProxy) -> some Gesture {
    DragGesture()
      .onChanged { value in
        guard !isSearchActive else { return }
        hideScrollHint()
        
        withAnimation(.interactiveSpring()) {
          let translation = value.translation.height
          draggedOffset = translation
          
          let newHeight = previousHeight - translation
          height = min(max(newHeight, 100), geometry.size.height * 0.93)
          
          if height < geometry.size.height * 0.40 {
            showingFilters = false
            selectedClinic = nil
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
            selectedClinic = nil
          }
        }
      }
  }
}

// MARK: - Components 
// TODO: Move to separate file

private extension ResultsPanel {
  func hideScrollHint() {
    if !hasSeenScrollHint {
      hasSeenScrollHint = true
      UserDefaults.standard.set(true, forKey: ResultsPanel.scrollHintDefaultsKey)
    }
    if showScrollHint {
      withAnimation(.easeOut(duration: 0.25)) {
        showScrollHint = false
      }
    }
  }

  func evaluateScrollHintVisibility() {
    let dismissed = UserDefaults.standard.bool(forKey: ResultsPanel.scrollHintDefaultsKey)
    hasSeenScrollHint = dismissed

    if filteredClinics.count > 1 {
      if !dismissed && !showScrollHint {
        hasSeenScrollHint = true
        UserDefaults.standard.set(true, forKey: ResultsPanel.scrollHintDefaultsKey)
        withAnimation(.easeInOut(duration: 0.25)) {
          showScrollHint = true
        }
      }
    } else {
      showScrollHint = false
    }
  }

  func panelEmptyState() -> (icon: String?, title: String, message: String?) {
    let trimmedQuery = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
    let filtersActive = selectedWaitTime != .all || selectedDistance != .all
    
    if !trimmedQuery.isEmpty {
      let truncatedQuery = trimmedQuery.count > 32 ? "\(trimmedQuery.prefix(32))..." : trimmedQuery
      return (
        icon: "magnifyingglass",
        title: "No clinics match \"\(truncatedQuery)\"",
        message: "Try a different search term or clear filters to discover more clinics."
      )
    }
    
    if filtersActive {
      return (
        icon: "line.horizontal.3.decrease.circle",
        title: "No clinics match your filters",
        message: "Relax wait time or distance filters to surface nearby clinics."
      )
    }
    
    if viewModel.clinics.isEmpty {
      return (
        icon: "mappin.slash",
        title: "Clinics will appear here soon",
        message: "Clinics in your area will show as soon as locations share availability."
      )
    }
    
    return (
      icon: "mappin.circle",
      title: "No clinics to show right now",
      message: "Zoom out or adjust filters to explore clinics nearby."
    )
  }
  
  func emptyClinicsPlaceholder() -> some View {
    let emptyState = panelEmptyState()
    
    return VStack(spacing: 12) {
      EmptyStateView(
        systemImageName: emptyState.icon,
        title: emptyState.title,
        message: emptyState.message,
        backgroundStyle: .none
      )
      .padding(.horizontal, 16)
      .padding(.top, 12)
      
      Spacer(minLength: 0)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}

struct FilterChip: View {
  let title: String
  let isSelected: Bool
  let action: () -> Void
  
  var body: some View {
    Button(action: action) {
      Text(title)
        .font(.system(size: 15, weight: .medium))
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(isSelected ? Color.teal : Color.gray.opacity(0.1))
        .foregroundColor(isSelected ? .white : .primary)
        .cornerRadius(20)
    }
  }
}

private struct ScrollHintOverlay: View {
  @State private var animate = false
  
  var body: some View {
    VStack(spacing: 8) {
      Image(systemName: "chevron.compact.down")
        .font(.system(size: 30, weight: .medium))
        .foregroundColor(.secondary)
        .offset(y: animate ? 6 : 0)
        .animation(
          Animation.easeInOut(duration: 1.1)
            .repeatForever(autoreverses: true),
          value: animate
        )
      
      Text("Swipe up to explore more clinics")
        .font(.caption)
        .fontWeight(.semibold)
        .foregroundColor(.secondary)
    }
    .frame(maxWidth: .infinity)
    .padding(.vertical, 18)
    .background(
      LinearGradient(
        gradient: Gradient(colors: [
          Color.white.opacity(0),
          Color.white.opacity(0.95)
        ]),
        startPoint: .top,
        endPoint: .bottom
      )
    )
    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    .onAppear {
      animate = true
    }
  }
}

private struct ClinicImageView: View {
  let imageURL: String?
  
  var body: some View {
    AsyncImage(url: URL(string: imageURL ?? "")) { image in
      image
        .resizable()
        .aspectRatio(contentMode: .fill)
    } placeholder: {
      Image(systemName: "building.2")
        .resizable()
        .aspectRatio(contentMode: .fit)
        .foregroundColor(.gray)
        .padding(40)
    }
    .frame(maxWidth: .infinity)
    .frame(height: 200)
    .background(Color.gray.opacity(0.1))
    .clipShape(RoundedRectangle(cornerRadius: 16))
  }
}

private struct ClinicTitleSection: View {
  let clinic: Clinic
  
  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      Text(clinic.name)
        .font(.title2)
        .fontWeight(.bold)
      
      HStack(spacing: 4) {
        ForEach(0..<5) { index in
          Image(systemName: index < Int(clinic.rating) ? "star.fill" : "star")
            .foregroundColor(.yellow)
        }
        Text("(\(clinic.numberOfRatings))")
          .foregroundColor(.secondary)
      }
      .font(.subheadline)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}

private struct ServicesSection: View {
  let services: [String]
  
  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      Label("Services", systemImage: "list.bullet.clipboard")
        .font(.headline)
        .foregroundColor(.secondary)
      
      FlowLayout(spacing: 8) {
        ForEach(services, id: \.self) { service in
          Text(service)
            .font(.subheadline)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color.teal.opacity(0.1))
            .foregroundColor(.teal)
            .cornerRadius(16)
        }
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(16)
    .background(Color.gray.opacity(0.1))
    .cornerRadius(12)
  }
}
