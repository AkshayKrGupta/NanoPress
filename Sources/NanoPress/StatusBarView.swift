//
//  StatusBarView.swift
//  NanoPress
//
//  Created by Akshay Kumar Gupta on 16/12/25.
//  Copyright © 2025 Akshay Kumar Gupta. All rights reserved.
//

import SwiftUI
import AppKit

struct StatusBarView: View {
    let progress: Double
    let statusMessage: String
    let completedCount: Int
    let totalCount: Int
    
    var body: some View {
        HStack(spacing: FrostTheme.Spacing.md) {
            // Processing Indicator or Checkmark Icon
            if progress < 1.0 && progress > 0.0 {
                ProgressView(value: progress)
                    .progressViewStyle(.linear)
                    .tint(FrostTheme.Colors.brand)
                    .frame(width: 80)
            } else {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(progress >= 1.0 ? FrostTheme.Colors.success : .secondary)
                    .font(.system(size: 15))
            }
            
            // Status Text
            VStack(alignment: .leading, spacing: 1) {
                Text(statusMessage)
                    .font(.secondarySubhead)
                    .fontWeight(.medium)
                
                if totalCount > 0 {
                    Text("\(completedCount) of \(totalCount) items processed")
                        .font(.tagCaption)
                        .foregroundStyle(.secondary)
                }
            }
            .layoutPriority(1)
            
            Spacer()
            
            Link("NanoPress v1.0.0", destination: URL(string: "https://github.com/AkshayKrGupta/NanoPress")!)
                .font(.tagCaption)
                .foregroundStyle(.secondary)
                .onHover { isHovering in
                    if isHovering {
                        NSCursor.pointingHand.push()
                    } else {
                        NSCursor.pop()
                    }
                }
        }
        .padding(.horizontal, FrostTheme.Spacing.lg)
        .padding(.vertical, FrostTheme.Spacing.sm)
        .background(.ultraThinMaterial)
    }
}
