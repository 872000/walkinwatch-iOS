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
  @State private var region = MKCoordinateRegion(
    center: CLLocationCoordinate2D(latitude: 43.4689, longitude: -79.6987),
    span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
  )
  @State private var showingPanel = true
  @State private var panelHeight: CGFloat = 300
  @State private var hasCenteredOnUserLocation = false  // Track initial centering
  @State private var draggedOffset: CGFloat = 0  // Add this state variable
  
  let clinics: [Clinic] = [
    Clinic(name: "Clinic A",
           waitTime: "15 min",
           distance: "0.5 mi",
           coordinate: CLLocationCoordinate2D(latitude: 43.4695, longitude: -79.6990)),
    Clinic(name: "Clinic B",
           waitTime: "10 min",
           distance: "1.2 mi",
           coordinate: CLLocationCoordinate2D(latitude: 43.4680, longitude: -79.6975))
  ]
  
  func centerMapOnClinic(_ clinic: Clinic) {
    centerMap(on: clinic.coordinate)
  }
  
  func centerMap(on coordinate: CLLocationCoordinate2D) {
    withAnimation(.easeInOut(duration: 0.5)) {
      let screenHeight = UIScreen.main.bounds.height
      let visibleMapHeight = screenHeight - panelHeight
      let proportion = visibleMapHeight / screenHeight
      
      // Set desired zoom level (roughly 10km)
      let zoomSpan = MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
      
      // Calculate offset based on the new zoom level
      let latitudeShift = zoomSpan.latitudeDelta * -(0.65 - proportion / 2)
      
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
        annotationItems: clinics
      ) { clinic in
        MapAnnotation(coordinate: clinic.coordinate) {
          VStack(spacing: 0) {
            Text("\(clinic.name)")
              .font(.caption)
              .padding(4)
              .background(Color.white)
              .cornerRadius(8)
              .shadow(radius: 2)
            
            Text(clinic.waitTime)
              .font(.caption2)
              .padding(2)
              .background(Color.white)
              .cornerRadius(6)
              .shadow(radius: 2)
            
            Image(systemName: "mappin.circle.fill")
              .font(.title)
              .foregroundColor(.blue)
          }
        }
      }
      .onReceive(locationManager.$location) { location in
        if let location = location {
          centerMap(on: location.coordinate)
          
          if !hasCenteredOnUserLocation {
            hasCenteredOnUserLocation = true
          }
        }
      }
      .ignoresSafeArea()
      
      ResultsPanel(height: $panelHeight,
                   showingPanel: $showingPanel,
                   draggedOffset: $draggedOffset,
                   clinics: clinics,
                   onClinicSelected: centerMapOnClinic)
      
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
          .padding()
          .padding(.bottom, showingPanel ? panelHeight + draggedOffset : 100)
        }
      }
    }
    .onAppear {
      if let initialLocation = locationManager.location?.coordinate {
        centerMap(on: initialLocation)
        hasCenteredOnUserLocation = true
      }
    }
  }
}

struct ResultsPanel: View {
  @Binding var height: CGFloat
  @Binding var showingPanel: Bool
  @Binding var draggedOffset: CGFloat
  @State private var previousHeight: CGFloat = 300
  
  let clinics: [Clinic]
  let onClinicSelected: (Clinic) -> Void
  
  var body: some View {
    GeometryReader { geometry in
      VStack(spacing: 0) {
        Spacer()
        VStack {
          Handle()
          Text("Nearby Clinics")
            .font(.headline)
            .padding()
          
          List(clinics) { clinic in
            ClinicRow(clinic: clinic)
              .onTapGesture {
                onClinicSelected(clinic)
              }
          }
          .listStyle(PlainListStyle())
        }
        .frame(height: height + draggedOffset)
        .background(Color.white)
        .cornerRadius(20, corners: [.topLeft, .topRight])
        .offset(y: showingPanel ? 0 : geometry.size.height - 40)
        .gesture(
          DragGesture()
            .onChanged { value in
              withAnimation(.interactiveSpring()) {
                let translation = value.translation.height
                draggedOffset = translation
                
                let newHeight = previousHeight - translation
                height = min(max(newHeight, 100), geometry.size.height * 0.9)
              }
            }
            .onEnded { value in
              withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                previousHeight = height
                draggedOffset = 0
                showingPanel = height > 150
              }
            }
        )
      }
      .edgesIgnoringSafeArea(.bottom)
    }
  }
}

struct ClinicRow: View {
  let clinic: Clinic
  
  var body: some View {
    HStack {
      Image(systemName: "building.2")
        .resizable()
        .frame(width: 50, height: 50)
      
      VStack(alignment: .leading) {
        Text(clinic.name)
          .font(.headline)
        Text("Wait Time: \(clinic.waitTime)")
          .font(.subheadline)
      }
      
      Spacer()
      
      Text(clinic.distance)
        .font(.caption)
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

extension View {
  func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
    clipShape(RoundedCorner(radius: radius, corners: corners))
  }
}

struct RoundedCorner: Shape {
  var radius: CGFloat = .infinity
  var corners: UIRectCorner = .allCorners
  
  func path(in rect: CGRect) -> Path {
    let path = UIBezierPath(roundedRect: rect,
                            byRoundingCorners: corners,
                            cornerRadii: CGSize(width: radius, height: radius))
    return Path(path.cgPath)
  }
}

#Preview {
  ContentView()
}
