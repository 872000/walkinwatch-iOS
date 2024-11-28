//
//  ContentView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-21.
//

// Sheridan College coordinates
// 43.4689, -79.6987

import SwiftUI
import MapKit
import CoreLocation

struct ContentView: View {
  @StateObject private var locationManager = LocationManager()
  @StateObject private var viewModel: ContentViewModel
  
  init() {
    let locationManager = LocationManager()
    _locationManager = StateObject(wrappedValue: locationManager)
    _viewModel = StateObject(wrappedValue: ContentViewModel(locationManager: locationManager))
  }
  
  @State private var region = MKCoordinateRegion(
    center: CLLocationCoordinate2D(latitude: 43.4689, longitude: -79.6987),
    span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
  )
  @State private var showingPanel = true
  @State private var panelHeight: CGFloat = 300
  @State private var hasCenteredOnUserLocation = false
  @State private var draggedOffset: CGFloat = 0
  @State private var isInitialSetupComplete = false
  @State private var selectedClinic: Clinic?
  @State private var showingFilters = false
  @State private var clusteredAnnotations: [ClusteredAnnotation] = []
  @State private var clusteringWorkItem: DispatchWorkItem?
  @State private var lastCenterLatitude: Double = 0
  @State private var lastCenterLongitude: Double = 0
  @State private var searchText = ""
  @State private var isSearching = false
  @State private var isSearchActive = false
  
  private func updateClustersWithDebounce() {
    clusteringWorkItem?.cancel()
    let workItem = DispatchWorkItem { [self] in
      clusteredAnnotations = viewModel.clusterAnnotations(clinics: viewModel.filteredClinics)
    }
    clusteringWorkItem = workItem
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05, execute: workItem)
  }
  
  func centerMapOnClinic(_ clinic: Clinic) {
    NSLog("Centering on clinic: \(clinic.name)")
    selectedClinic = clinic
    showingFilters = false
    
    // Dismiss keyboard and reset search state
    if isSearchActive {
        isSearchActive = false
        searchText = ""
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), 
            to: nil, from: nil, for: nil)
    }

    // Ensure panel is shown with correct height
    withAnimation(.spring()) {
        showingPanel = true
        panelHeight = 300
    }
    
    // Add slight delay to ensure UI updates are complete
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
        // Check if we need to zoom in
        let desiredZoomSpan = MKCoordinateSpan(latitudeDelta: 0.015, longitudeDelta: 0.015)
        let needsZoom = region.span.latitudeDelta > desiredZoomSpan.latitudeDelta * 0.1
        
        withAnimation(.easeInOut(duration: 0.5)) {
            let screenHeight = UIScreen.main.bounds.height
            let visibleMapHeight = screenHeight - panelHeight
            let proportion = visibleMapHeight / screenHeight
            
            let zoomSpan = needsZoom ? desiredZoomSpan : region.span
            let latitudeShift = zoomSpan.latitudeDelta * -(0.6 - proportion / 2)
            
            let adjustedCenter = CLLocationCoordinate2D(
                latitude: clinic.coordinate.latitude + latitudeShift,
                longitude: clinic.coordinate.longitude
            )
            
            region = MKCoordinateRegion(
                center: adjustedCenter,
                span: zoomSpan
            )
        }
    }
  }
  
  func centerMap(on coordinate: CLLocationCoordinate2D) {
    withAnimation(.easeInOut(duration: 0.5)) {
      let screenHeight = UIScreen.main.bounds.height
      let visibleMapHeight = screenHeight - panelHeight
      let proportion = visibleMapHeight / screenHeight
      
      let zoomSpan = MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
      let latitudeShift = zoomSpan.latitudeDelta * -(0.6 - proportion / 2)
      
      let adjustedCenter = CLLocationCoordinate2D(
        latitude: coordinate.latitude + latitudeShift,
        longitude: coordinate.longitude
      )
      
      region = MKCoordinateRegion(
        center: adjustedCenter,
        span: zoomSpan
      )
    }
  }
  
  private var searchBarWithAvatar: some View {
    HStack(spacing: 0) {
        // Search section
        HStack {
            Image(systemName: isSearchActive ? "arrow.backward" : "magnifyingglass")
                .foregroundColor(.gray)
                .padding(.leading, 12)
                .onTapGesture {
                    if isSearchActive {
                        isSearchActive = false
                        searchText = ""
                        showingPanel = true
                        panelHeight = 300
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), 
                            to: nil, from: nil, for: nil)
                    }
                }
            
            TextField("Search clinics...", text: $searchText, onEditingChanged: { editing in
                isSearchActive = editing
                if editing {
                    selectedClinic = nil
                    withAnimation(.spring()) {
                        showingPanel = true
                        panelHeight = UIScreen.main.bounds.height * 0.69
                    }
                }
            })
                .autocapitalization(.none)
                .disableAutocorrection(true)
            
            if !searchText.isEmpty {
                Button(action: {
                    searchText = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                        .padding(.trailing, 8)
                }
            }
        }
        
        // Divider
        Rectangle()
            .fill(Color.gray.opacity(0.2))
            .frame(width: 1, height: 24)
            .padding(.horizontal, 8)
        
        // Avatar section
        Button(action: {
            // Handle avatar tap
        }) {
            Image(systemName: "person.circle.fill")
                .resizable()
                .frame(width: 30, height: 30)
                .foregroundColor(.blue)
                .padding(.trailing, 12)
        }
    }
    .frame(height: 46)
    .background(
        Color(.systemBackground)
            .clipShape(Capsule())
            .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 5)
    )
    .padding(.horizontal)
    .padding(.top, 8)
  }
  
  var body: some View {
    ZStack {
      Map(
        coordinateRegion: $region,
        showsUserLocation: true,
        userTrackingMode: .none,
        annotationItems: clusteredAnnotations
      ) { cluster in
        MapAnnotation(coordinate: cluster.coordinate) {
          if cluster.clinics.count == 1 {
            // Single clinic marker
            SingleClinicMarker(
              clinic: cluster.clinics[0],
              isSelected: selectedClinic?.id == cluster.clinics[0].id,
              allClinics: viewModel.clinics
            )
            .onTapGesture {
              centerMapOnClinic(cluster.clinics[0])
            }
          } else {
            // Clustered clinics marker
            ClusterMarker(count: cluster.clinics.count)
              .onTapGesture {
                // Zoom in when cluster is tapped
                withAnimation {
                  region.span = MKCoordinateSpan(
                    latitudeDelta: region.span.latitudeDelta * 0.5,
                    longitudeDelta: region.span.longitudeDelta * 0.5
                  )
                  centerMap(on: cluster.coordinate)
                }
              }
          }
        }
      }
      .onReceive(locationManager.$location) { location in
        if let location = location, !isInitialSetupComplete {
          centerMap(on: location.coordinate)
          hasCenteredOnUserLocation = true
          WebSocketManager.shared.setInitialLocation(location.coordinate)
          isInitialSetupComplete = true
        }
      }
      .ignoresSafeArea()
      
      ResultsPanel(height: $panelHeight,
                   showingPanel: $showingPanel,
                   draggedOffset: $draggedOffset,
                   selectedClinic: $selectedClinic,
                   showingFilters: $showingFilters,
                   clinics: viewModel.clinics,
                   onClinicSelected: centerMapOnClinic)
      .environmentObject(viewModel)
      
      if !showingPanel {
        Button(action: {
          withAnimation(.spring()) {
            showingPanel = true
            panelHeight = 300
          }
        }) {
          VStack {
            Image(systemName: "chevron.up")
            Text("Show Clinics")
          }
          .padding()
          .background(Color.white)
          .cornerRadius(15)
        }
        .position(x: UIScreen.main.bounds.width / 2, y: UIScreen.main.bounds.height - 100)
      }
      
      VStack {
        searchBarWithAvatar
        Spacer()
        
        if !isSearchActive {
            HStack {
                Spacer()
                VStack(spacing: 8) {
                    Button(action: {
                        withAnimation(.spring()) {
                            showingFilters.toggle()
                            if showingFilters {
                                showingPanel = true
                                panelHeight = UIScreen.main.bounds.height * 0.7
                            }
                        }
                    }) {
                        Image(systemName: "line.3.horizontal.decrease")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(showingFilters ? .white : .black)
                            .frame(width: 44, height: 44)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(showingFilters ? Color.blue : Color(.systemBackground))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color(.systemGray5), lineWidth: 1)
                            )
                            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
                    }
                    
                    Button(action: {
                        if let userLocation = locationManager.location?.coordinate {
                            centerMap(on: userLocation)
                        }
                    }) {
                        Image(systemName: "location.fill")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(.black)
                            .frame(width: 44, height: 44)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color(.systemBackground))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color(.systemGray5), lineWidth: 1)
                            )
                            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
                    }
                }
                .padding(.trailing, 16)
                .padding(.bottom, showingPanel ? panelHeight + draggedOffset : 100)
            }
        }
      }
    }
    .onAppear {
      locationManager.manager.requestLocation()
      clusteredAnnotations = viewModel.clusterAnnotations(clinics: viewModel.filteredClinics)
    }
    .onChange(of: viewModel.mapRegion) { newRegion in
      if let newRegion = newRegion {
        withAnimation(.easeInOut(duration: 0.5)) {
          region = newRegion
        }
      }
    }
    .onChange(of: viewModel.filteredClinics) { newClinics in
      clusteredAnnotations = viewModel.clusterAnnotations(clinics: newClinics)
    }
    .onChange(of: region.span.latitudeDelta) { newSpan in
      viewModel.currentZoomLevel = newSpan
      updateClustersWithDebounce()
    }
    .onChange(of: region.center.latitude) { _ in
      updateClustersWithDebounce()
    }
    .onChange(of: region.center.longitude) { _ in
      updateClustersWithDebounce()
    }
    .onChange(of: searchText) { newValue in
      let filteredClinics = viewModel.clinics.filter { clinic in
        searchText.isEmpty || 
        clinic.name.localizedCaseInsensitiveContains(searchText)
      }
      viewModel.filteredClinics = filteredClinics
    }
  }
}

struct Handle: View {
  var body: some View {
    RoundedRectangle(cornerRadius: 3)
      .fill(Color.gray)
      .frame(width: 40, height: 5)
      .padding(.top, 10)
  }
}

#Preview {
  ContentView()
}
