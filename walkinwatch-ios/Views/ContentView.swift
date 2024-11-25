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
    if !showingPanel {
      withAnimation(.spring()) {
        showingPanel = true
        panelHeight = 300
      }
    }
    
    // Check if we need to zoom in
    let desiredZoomSpan = MKCoordinateSpan(latitudeDelta: 0.015, longitudeDelta: 0.015)
    let needsZoom = region.span.latitudeDelta > desiredZoomSpan.latitudeDelta * 0.1
    
    withAnimation(.easeInOut(duration: 0.5)) {
      let screenHeight = UIScreen.main.bounds.height
      let visibleMapHeight = screenHeight - panelHeight
      let proportion = visibleMapHeight / screenHeight
      
      let zoomSpan = needsZoom ? desiredZoomSpan : region.span
      let latitudeShift = zoomSpan.latitudeDelta * -(0.7 - proportion / 2)
      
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
  
  func centerMap(on coordinate: CLLocationCoordinate2D) {
    withAnimation(.easeInOut(duration: 0.5)) {
      let screenHeight = UIScreen.main.bounds.height
      let visibleMapHeight = screenHeight - panelHeight
      let proportion = visibleMapHeight / screenHeight
      
      let zoomSpan = MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
      let latitudeShift = zoomSpan.latitudeDelta * -(0.7 - proportion / 2)
      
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
        Spacer()
        HStack {
          Spacer()
          VStack(spacing: 16) {
            Button(action: {
              withAnimation(.spring()) {
                showingFilters.toggle()
                if showingFilters {
                  showingPanel = true
                  panelHeight = UIScreen.main.bounds.height * 0.7
                }
              }
            }) {
              Image(systemName: "line.3.horizontal.decrease.circle.fill")
                .font(.title)
                .foregroundColor(.white)
                .padding()
                .background(showingFilters ? Color.blue : Color.gray)
                .clipShape(Circle())
                .shadow(radius: 10)
            }
            
            Button(action: {
              if let userLocation = locationManager.location?.coordinate {
                centerMap(on: userLocation)
              }
            }) {
              Image(systemName: "location.fill")
                .font(.title)
                .foregroundColor(.white)
                .padding()
                .background(Color.blue)
                .clipShape(Circle())
                .shadow(radius: 10)
            }
          }
          .padding()
          .padding(.bottom, showingPanel ? panelHeight + draggedOffset : 100)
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
