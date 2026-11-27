//
//  CompletedFileRowView.swift
//  NanoPress
//
//  Created by Akshay Kumar Gupta on 16/12/25.
//  Copyright © 2025 Akshay Kumar Gupta. All rights reserved.
//

import SwiftUI
import AppKit

struct CompletedFileRowView: View {
    let result: CompressionResult
    
    var body: some View {
        HStack(spacing: FrostTheme.Spacing.md) {
            ThumbnailView(url: result.originalURL)
            
            VStack(alignment: .leading, spacing: 3) {
                Text(result.originalURL.lastPathComponent)
                    .font(.bodyMedium)
                    .fontWeight(.semibold)
                    .lineLimit(1)
                
                if let error = result.error {
                    HStack(spacing: 4) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(FrostTheme.Colors.destructive)
                        Text(error)
                            .font(.tagCaption)
                            .foregroundStyle(FrostTheme.Colors.destructive)
                            .lineLimit(1)
                    }
                } else {
                    HStack(spacing: 6) {
                        Text(formatBytes(result.originalSize))
                            .font(.tagCaption)
                            .strikethrough(true)
                            .foregroundStyle(.secondary)
                        
                        Image(systemName: "arrow.right")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(.secondary)
                            
                        Text(formatBytes(result.newSize))
                            .font(.secondarySubhead)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                    
                        if result.originalSize > 0 {
                            let saving = Double(result.originalSize - result.newSize) / Double(result.originalSize) * 100
                            Text("(-\(Int(max(0, saving)))%)")
                                .font(.tagCaption)
                                .fontWeight(.bold)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(saving > 0 ? FrostTheme.Colors.success.opacity(0.15) : Color.orange.opacity(0.15))
                                .foregroundStyle(saving > 0 ? FrostTheme.Colors.success : Color.orange)
                                .cornerRadius(4)
                        }
                    }
                }
            }
            
            Spacer()
            
            // Action Buttons
            HStack(spacing: 6) {
                Button(action: {
                    QuickLookComparisonManager.shared.showComparison(
                        original: result.originalURL,
                        compressed: result.destinationURL
                    )
                }) {
                    Image(systemName: "rectangle.split.2x1")
                        .font(.system(size: 13))
                }
                .frostButton()
                .help("Compare Before/After")
                
                Button(action: {
                    NSWorkspace.shared.open(result.destinationURL)
                }) {
                    Image(systemName: "eye.fill")
                        .font(.system(size: 13))
                }
                .frostButton()
                .help("Preview")
                
                Button(action: {
                    NSWorkspace.shared.activateFileViewerSelecting([result.destinationURL])
                }) {
                    Image(systemName: "folder.fill")
                        .font(.system(size: 13))
                }
                .frostButton()
                .help("Show in Finder")
            }
            
            if result.error != nil {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(FrostTheme.Colors.destructive)
                    .font(.system(size: 18))
            } else {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(FrostTheme.Colors.success)
                    .font(.system(size: 18))
            }
        }
        .frostCard(cornerRadius: FrostTheme.CornerRadius.medium, padding: 10)
        .onDrag {
            return NSItemProvider(contentsOf: result.destinationURL) ?? NSItemProvider()
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(result.error != nil ?
            "\(result.originalURL.lastPathComponent), processing failed: \(result.error ?? "unknown error")" :
            "\(result.originalURL.lastPathComponent), original size \(formatBytes(result.originalSize)), optimized size \(formatBytes(result.newSize))"
        )
    }
    
    private func formatBytes(_ bytes: Int64) -> String {
        let bcf = ByteCountFormatter()
        bcf.allowedUnits = [.useAll]
        bcf.countStyle = .file
        return bcf.string(fromByteCount: bytes)
    }
}
