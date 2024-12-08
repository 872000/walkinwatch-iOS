//
//  FlowLayout.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-12-08.
//

import SwiftUI

struct FlowLayout: Layout {
  var spacing: CGFloat
  
  init(spacing: CGFloat = 8) {
    self.spacing = spacing
  }
  
  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
    let rows = computeRows(proposal: proposal, subviews: subviews)
    
    var height: CGFloat = 0
    for row in rows {
      height += row.height
    }
    
    height += spacing * CGFloat(max(0, rows.count - 1))
    
    return CGSize(width: proposal.width ?? 0, height: height)
  }
  
  func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
    let rows = computeRows(proposal: proposal, subviews: subviews)
    
    var y = bounds.minY
    for row in rows {
      var x = bounds.minX
      
      for element in row.elements {
        let position = CGPoint(x: x, y: y)
        element.subview.place(at: position, proposal: ProposedViewSize(row.elementSize))
        x += element.size.width + spacing
      }
      
      y += row.height + spacing
    }
  }
  
  private func computeRows(proposal: ProposedViewSize, subviews: Subviews) -> [Row] {
    var rows: [Row] = []
    var currentRow = Row()
    var x: CGFloat = 0
    
    let maxWidth = proposal.width ?? 0
    
    for subview in subviews {
      let size = subview.sizeThatFits(.unspecified)
      
      if x + size.width > maxWidth && !currentRow.elements.isEmpty {
        rows.append(currentRow)
        currentRow = Row()
        x = 0
      }
      
      currentRow.elements.append(Element(subview: subview, size: size))
      x += size.width + spacing
    }
    
    if !currentRow.elements.isEmpty {
      rows.append(currentRow)
    }
    
    return rows
  }
  
  private struct Element {
    let subview: LayoutSubview
    let size: CGSize
  }
  
  private struct Row {
    var elements: [Element] = []
    
    var height: CGFloat {
      elements.map(\.size.height).max() ?? 0
    }
    
    var elementSize: CGSize {
      let maxHeight = height
      return CGSize(width: elements.map(\.size.width).max() ?? 0, height: maxHeight)
    }
  }
}
