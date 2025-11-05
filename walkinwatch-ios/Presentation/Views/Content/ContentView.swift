//
//  ContentView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-21.
//

// Note:
// Sheridan College coordinates
// 43.4689, -79.6987

import SwiftUI
import MapKit
import CoreLocation

struct ContentView: View {
    @StateObject private var locationManager = LocationManager()
    @StateObject private var viewModel: ContentViewModel
    @StateObject private var appointmentsViewModel = AppointmentsViewModel()
    @EnvironmentObject private var authViewModel: AuthViewModel
    
    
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
    @State private var searchText = ""
    @State private var isSearchActive = false
    @State private var showingAccount = false
    @State private var isWebSocketConnected = WebSocketManager.shared.webSocket?.isConnected ?? false
    @State private var showingAuth = false
    @State private var pendingAppointmentAction: (() -> Void)?
    
    
    //Required for Chatbot View
    @State private var showingChatBotPopup = false
    
    var body: some View {
        let maxPanelHeight = UIScreen.main.bounds.height * 0.79
        let currentPanelHeight = panelHeight + draggedOffset
        let opacityValue = (maxPanelHeight - currentPanelHeight) / 100
        
        ZStack(alignment: .top) {
            GeometryReader { geometry in
                Color.clear.overlay {
                    if isWebSocketConnected {
                        ZStack {
              MapView(
                              region: $region,
                              selectedClinic: $selectedClinic,
                              clusteredAnnotations: clusteredAnnotations,
                              allClinics: viewModel.clinics,
                              onClinicSelected: centerMapOnClinic,
                              onClusterTapped: { coordinate in
                                  withAnimation {
                                      region.span = MKCoordinateSpan(
                                          latitudeDelta: region.span.latitudeDelta * 0.5,
                                          longitudeDelta: region.span.longitudeDelta * 0.5
                                      )
                                      centerMap(on: coordinate)
                                  }
                              }
                          )
                          .onReceive(locationManager.$location) { location in
                              if let location = location, !isInitialSetupComplete {
                                  centerMap(on: location.coordinate)
                                  hasCenteredOnUserLocation = true
                                  WebSocketManager.shared.setInitialLocation(location.coordinate)
                                  isInitialSetupComplete = true
                              }
                          }
                          .ignoresSafeArea()
                          .zIndex(0)
                          
              if let emptyState = mapEmptyState(), !isSearchActive {
                VStack {
                  EmptyStateView(
                    systemImageName: emptyState.icon,
                    title: emptyState.title,
                    message: emptyState.message,
                    layout: .inline
                  )
                  .padding(.horizontal, 16)
                  .padding(.top, 84)
                  Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.bottom, showingPanel
                         ? max(CGFloat(24), panelHeight + draggedOffset + 24)
                         : 120)
                .allowsHitTesting(false)
                .transition(.opacity)
                .zIndex(1)
              }
            }
            
                        if isSearchActive {
                            Color(.systemBackground)
                                .ignoresSafeArea()
                                .transition(.opacity)
                                .zIndex(1.5)
                        }
            
                        if !isSearchActive {
                            VStack {
                                Spacer()
                                HStack {
                                    Spacer()
                                    MapControlsView(
                                        onLocationButtonTapped: {
                                            if let userLocation = locationManager.location?.coordinate {
                                                centerMap(on: userLocation)
                                            }
                                        }
                                    )
                                    .padding(.trailing, 16)
                                    .padding(.bottom, showingPanel ? panelHeight + draggedOffset : 100)
                                    .opacity(min(1.0, opacityValue))
                                }
                            }
                            .zIndex(1)
                        }
                        
                        // Results Panel layer
                        ResultsPanel(
                            height: $panelHeight,
                            showingPanel: $showingPanel,
                            draggedOffset: $draggedOffset,
                            selectedClinic: $selectedClinic,
                            showingFilters: $showingFilters,
                            isSearchActive: $isSearchActive,
                            clinics: viewModel.clinics,
                            searchQuery: searchText,
              onClinicSelected: centerMapOnClinic
                        )
                        .environmentObject(viewModel)
                        .zIndex(2)
                        
                        if !showingPanel {
                            ShowClinicsButton {
                                withAnimation(.spring()) {
                                    showingPanel = true
                                    panelHeight = 300
                                }
                            }
                            .zIndex(2)
                        }
                    } else {
                        LoadingView()
                    }
                }
            }
            if isWebSocketConnected {
                SearchBarView(
                    searchText: $searchText,
                    isSearchActive: $isSearchActive,
                    showingPanel: $showingPanel,
                    panelHeight: $panelHeight,
                    showingFilters: $showingFilters,
                    isAuthenticated: .constant(authViewModel.currentUser != nil),
                    showingAccount: $showingAccount
                )
                .environmentObject(authViewModel)
                .padding(.horizontal, SearchBarLayout.horizontalPadding)
                .padding(.top, SearchBarLayout.topPadding)
                .zIndex(5)
            }
            
            if !isSearchActive {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                showingChatBotPopup.toggle()
                            }
                        }) {
                            Image(systemName: "message.fill")
                                .font(.system(size: 22, weight: .medium))
                                .foregroundColor(.white)
                                .frame(width: 56, height: 56)
                                .background(Color.teal)
                                .clipShape(Circle())
                                .shadow(color: Color.teal.opacity(0.25), radius: 10, x: 0, y: 6)
                        }
                        .accessibilityLabel("Open chat assistant")
                        .padding(.trailing, 20)
                        .padding(.bottom, 28)
                    }
                }
                .zIndex(3)
            }
            
            // ChatBot Popup Overlay
            if showingChatBotPopup {
                VStack {
                    Spacer()
                    ChatBotPopupView(
                        isPresented: $showingChatBotPopup,
                        contentViewModel: viewModel,
                        appointmentsViewModel: appointmentsViewModel
                    )
                        .frame(width: 320, height: 400)
                        .background(Color(.systemBackground))
                        .cornerRadius(16)
                        .shadow(radius: 8)
                        .padding(.bottom, 80) 
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                .zIndex(4)
                
            } // END OF Chatbot Popup Overlay
            
        }
        .sheet(isPresented: $showingAccount) {
            if authViewModel.currentUser != nil {
                AccountView(isAuthenticated: .constant(true))
                    .environmentObject(authViewModel)
            } else {
                AuthView(isAuthenticated: .constant(authViewModel.currentUser != nil)) {
                    showingAccount = false
                }
                .environmentObject(authViewModel)
            }
        }
        .sheet(isPresented: $showingAuth) {
            AuthView(isAuthenticated: .constant(authViewModel.currentUser != nil)) {
                showingAuth = false
                if authViewModel.currentUser != nil {
                    pendingAppointmentAction?()
                    pendingAppointmentAction = nil
                }
            }
            .environmentObject(authViewModel)
        }
        .onAppear {
            isWebSocketConnected = WebSocketManager.shared.webSocket?.isConnected ?? false
            
            locationManager.manager.requestWhenInUseAuthorization()
            locationManager.manager.requestLocation()
            
            clusteredAnnotations = viewModel.clusterAnnotations(clinics: viewModel.filteredClinics)
            
            WebSocketManager.shared.connectionStateHandler = { isConnected in
                withAnimation {
                    isWebSocketConnected = isConnected
                }
            }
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
        .onChange(of: viewModel.clinics) { clinics in
            print("🧭 Nearby Clinics (\(clinics.count)):")
                for clinic in clinics {
                    print("🏥 \(clinic.name) – \(clinic.distance), Wait: \(clinic.waitTime)")
                }
      guard let current = selectedClinic else { return }
      if let updated = clinics.first(where: { $0.id == current.id }) {
        selectedClinic = updated
      }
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
    
    func centerMapOnClinic(_ clinic: Clinic) {
        NSLog("Centering on clinic: \(clinic.name)")
        selectedClinic = clinic
        showingFilters = false
        
        if isSearchActive {
            isSearchActive = false
            searchText = ""
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                            to: nil, from: nil, for: nil)
        }
        
        withAnimation(.spring()) {
            showingPanel = true
            panelHeight = 300
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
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
    
    private func updateClustersWithDebounce() {
        clusteringWorkItem?.cancel()
        let workItem = DispatchWorkItem { [self] in
            clusteredAnnotations = viewModel.clusterAnnotations(clinics: viewModel.filteredClinics)
        }
        clusteringWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05, execute: workItem)
    }
    
    func handleAppointmentBooking(action: @escaping () -> Void) {
        if authViewModel.currentUser == nil {
            pendingAppointmentAction = action
            showingAuth = true
        } else {
            action()
        }
    }
  
  private func mapEmptyState() -> (icon: String?, title: String, message: String?)? {
    guard viewModel.filteredClinics.isEmpty else { return nil }
    
    let trimmedQuery = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    
    if !trimmedQuery.isEmpty {
      let truncatedQuery = trimmedQuery.count > 32 ? "\(trimmedQuery.prefix(32))..." : trimmedQuery
      return (
        icon: "magnifyingglass",
        title: "No clinics match \"\(truncatedQuery)\"",
        message: "Try a different name, adjust your filters, or zoom out to see more clinics."
      )
    }
    
    if !viewModel.clinics.isEmpty {
      return (
        icon: "line.horizontal.3.decrease.circle",
        title: "No clinics match your filters yet",
        message: "Relax your filters or zoom out on the map to explore more clinics nearby."
      )
    }
    
    return (
      icon: "mappin.slash",
      title: "Clinics are not available here yet",
      message: "We’ll surface clinics once nearby locations share availability."
    )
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
