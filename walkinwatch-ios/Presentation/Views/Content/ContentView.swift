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
                        
                        if !isSearchActive {
                            VStack {
                                Spacer()
                                HStack {
                                    Spacer()
                                    MapControlsView(
                                        showingFilters: $showingFilters,
                                        showingPanel: $showingPanel,
                                        panelHeight: $panelHeight,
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
                    isAuthenticated: .constant(authViewModel.currentUser != nil),
                    showingAccount: $showingAccount
                )
                .environmentObject(authViewModel)
                .padding(.horizontal)
                .padding(.top, 8)
                .background(Color.white.opacity(0.001))
            }
            
            //This is for Chatbot Page
            // Floating button to open chat
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button(action: {
                        withAnimation {
                            showingChatBotPopup.toggle()
                        }
                    }) {
                        Image(systemName: "message.fill")
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.blue)
                            .clipShape(Circle())
                            .shadow(radius: 4)
                    }
                    .padding(.trailing, 16)
                    .padding(.bottom, 16)
                }
            }
            .zIndex(3)
            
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
                        .padding(.bottom, 80) // float above map controls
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
