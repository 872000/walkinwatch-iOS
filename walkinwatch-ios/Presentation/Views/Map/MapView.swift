//
//  MapView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-28.
//

import SwiftUI
import MapKit

struct MapView: View {
  @Binding var region: MKCoordinateRegion
  @Binding var selectedClinic: Clinic?
  let clusteredAnnotations: [ClusteredAnnotation]
  let allClinics: [Clinic]
  let onClinicSelected: (Clinic) -> Void
  let onClusterTapped: (CLLocationCoordinate2D) -> Void
  
  var body: some View {
      Map(
        coordinateRegion: $region,
        showsUserLocation: true,
        userTrackingMode: .none,
        annotationItems: clusteredAnnotations
      ) { cluster in
        MapAnnotation(coordinate: cluster.coordinate) {
          if cluster.clinics.count == 1 {
            SingleClinicMarker(
              clinic: cluster.clinics[0],
              isSelected: selectedClinic?.id == cluster.clinics[0].id,
              allClinics: allClinics
            )
            .onTapGesture {
              onClinicSelected(cluster.clinics[0])
            }
          } else {
            ClusterMarker(count: cluster.clinics.count)
              .onTapGesture {
                onClusterTapped(cluster.coordinate)
              }
          }
        }
      }
      .ignoresSafeArea()
      .mapControls {
        MapScaleView()
          .mapControlVisibility(.hidden)
      }
  }
} 
