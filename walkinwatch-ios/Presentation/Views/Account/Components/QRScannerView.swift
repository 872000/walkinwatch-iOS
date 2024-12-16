//
//  QRScannerView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-16.
//

import SwiftUI

struct QRScannerView: View {
  let appointmentId: String
  let scanType: ScanType
  @Environment(\.dismiss) private var dismiss
  @StateObject private var viewModel = QRScannerViewModel()
  
  enum ScanType {
    case checkIn
    case startService
    
    var title: String {
      switch self {
      case .checkIn: return "Check-in Scanner"
      case .startService: return "Start Service Scanner"
      }
    }
    
    var scanningMessage: String {
      switch self {
      case .checkIn: return "Scanning for check-in QR code..."
      case .startService: return "Scanning for start service QR code..."
      }
    }
    
    var successMessage: String {
      switch self {
      case .checkIn: return "Successfully checked in!"
      case .startService: return "Service started successfully!"
      }
    }
  }
  
  var body: some View {
    NavigationView {
      VStack(spacing: 20) {
        ZStack {
          Color.black
            .frame(height: 300)
            .cornerRadius(12)
          
          if viewModel.isScanning {
            VStack {
              Rectangle()
                .fill(Color.green.opacity(0.3))
                .frame(height: 2)
                .offset(y: viewModel.scanLineOffset)
                .animation(
                  Animation.easeInOut(duration: 2)
                    .repeatForever(autoreverses: true),
                  value: viewModel.scanLineOffset
                )
            }
          }
          
          Rectangle()
            .stroke(Color.green, lineWidth: 2)
            .frame(width: 200, height: 200)
          
          if viewModel.showSuccess {
            Image(systemName: "checkmark.circle.fill")
              .resizable()
              .frame(width: 100, height: 100)
              .foregroundColor(.green)
              .transition(.scale.combined(with: .opacity))
          }
        }
        
        Text(viewModel.statusMessage)
          .foregroundColor(.secondary)
          .multilineTextAlignment(.center)
          .padding()
        
        if viewModel.isError {
          Text(viewModel.errorMessage ?? "An error occurred")
            .foregroundColor(.red)
            .padding()
        }
        
        if !viewModel.isScanning && !viewModel.showSuccess {
          Button(action: {
            Task {
              await viewModel.simulateScan(appointmentId: appointmentId, scanType: scanType)
            }
          }) {
            HStack {
              Image(systemName: "qrcode.viewfinder")
              Text("Start Scanning")
            }
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(8)
            .padding(.horizontal)
          }
        }
      }
      .navigationTitle(scanType.title)
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .navigationBarTrailing) {
          Button("Done") {
            dismiss()
          }
        }
      }
    }
    .onAppear {
      viewModel.dismiss = dismiss
    }
  }
}

@MainActor
class QRScannerViewModel: ObservableObject {
  @Published var isScanning = false
  @Published var showSuccess = false
  @Published var scanLineOffset: CGFloat = -100
  @Published var statusMessage = "Ready to scan"
  @Published var isError = false
  @Published var errorMessage: String?
  
  var dismiss: DismissAction?
  
  func simulateScan(appointmentId: String, scanType: QRScannerView.ScanType) async {
    isScanning = true
    isError = false
    errorMessage = nil
    statusMessage = scanType.scanningMessage
    scanLineOffset = 100
    
    try? await Task.sleep(nanoseconds: 2 * 1_000_000_000)
    
    do {
      switch scanType {
      case .checkIn:
        try await AppointmentService.shared.checkIn(appointmentId: appointmentId)
      case .startService:
        try await AppointmentService.shared.startService(appointmentId: appointmentId)
      }
      
      isScanning = false
      showSuccess = true
      statusMessage = scanType.successMessage
      
      try? await Task.sleep(nanoseconds: 1_500_000_000)
      NotificationCenter.default.post(name: .appointmentStatusUpdated, object: nil)
      await MainActor.run {
        dismiss?()
      }
      
    } catch {
      isScanning = false
      isError = true
      errorMessage = error.localizedDescription
      statusMessage = "Scanning failed"
    }
  }
}

extension Notification.Name {
  static let appointmentStatusUpdated = Notification.Name("appointmentStatusUpdated")
} 
