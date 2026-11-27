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
    var totalSpaceSaved: Int64 = 0
    var skippedCount: Int = 0
    var onInspectSkipped: (() -> Void)? = nil
    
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
            
            // Prominent Storage Reclaimed Metric Badge (TwinPixCleaner Parity)
            if totalSpaceSaved > 0 {
                HStack(spacing: 5) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 11, weight: .bold))
                    Text("Reclaimed \(formatBytes(totalSpaceSaved))")
                        .font(.tagCaption)
                        .fontWeight(.bold)
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(FrostTheme.Colors.success.opacity(0.15))
                .foregroundStyle(FrostTheme.Colors.success)
                .cornerRadius(6)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .strokeBorder(FrostTheme.Colors.success.opacity(0.3), lineWidth: 1)
                )
            }
            
            // Skipped Files Badge
            if skippedCount > 0, let onInspect = onInspectSkipped {
                Button(action: onInspect) {
                    HStack(spacing: 4) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 10))
                        Text("\(skippedCount) Skipped")
                            .font(.tagCaption)
                            .fontWeight(.semibold)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(FrostTheme.Colors.warning.opacity(0.15))
                    .foregroundStyle(FrostTheme.Colors.warning)
                    .cornerRadius(6)
                }
                .buttonStyle(.plain)
                .help("Inspect skipped files & warnings")
            }
            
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
    
    private func formatBytes(_ bytes: Int64) -> String {
        let bcf = ByteCountFormatter()
        bcf.allowedUnits = [.useAll]
        bcf.countStyle = .file
        return bcf.string(fromByteCount: bytes)
    }
}
