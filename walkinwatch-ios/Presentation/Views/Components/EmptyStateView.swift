//
//  EmptyStateView.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2025-10-16.
//

import SwiftUI

struct EmptyStateView: View {
  let systemImageName: String?
  let title: String
  let message: String?
  var layout: Layout = .stacked
  var backgroundStyle: BackgroundStyle = .pill
  
  enum Layout {
    case stacked
    case inline
  }
  
  enum BackgroundStyle {
    case none
    case pill
  }
  
  var body: some View {
    switch backgroundStyle {
    case .pill:
      if layout == .inline {
        contentView
          .padding(.horizontal, 14)
          .padding(.vertical, 12)
          .background(.thinMaterial, in: Capsule())
      } else {
        contentView
          .padding(.horizontal, 16)
          .padding(.vertical, 14)
          .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
      }
    case .none:
      contentView
        .padding(.vertical, layout == .inline ? 0 : 4)
        .padding(.horizontal, layout == .inline ? 0 : 8)
    }
  }
  
  @ViewBuilder
  private var contentView: some View {
    switch layout {
    case .stacked:
      VStack(spacing: 8) {
        if let systemImageName {
          Image(systemName: systemImageName)
            .font(.system(size: 24, weight: .medium))
            .foregroundStyle(.teal)
        }
        
        Text(title)
          .font(.subheadline.weight(.semibold))
          .multilineTextAlignment(.center)
        
        if let message, !message.isEmpty {
          Text(message)
            .font(.footnote)
            .foregroundColor(.secondary)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
        }
      }
      .frame(maxWidth: .infinity, alignment: .center)
    case .inline:
      HStack(spacing: 8) {
        if let systemImageName {
          Image(systemName: systemImageName)
            .font(.system(size: 20, weight: .medium))
            .foregroundStyle(.teal)
        }
        
        VStack(alignment: .leading, spacing: 2) {
          Text(title)
            .font(.subheadline.weight(.semibold))
          if let message, !message.isEmpty {
            Text(message)
              .font(.footnote)
              .foregroundColor(.secondary)
          }
        }
        Spacer()
      }
    }
  }
}
