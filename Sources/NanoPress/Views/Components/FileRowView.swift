//
//  FileRowView.swift
//  NanoPress
//
//  Created by Akshay Kumar Gupta on 16/12/25.
//  Copyright © 2025 Akshay Kumar Gupta. All rights reserved.
//

import SwiftUI
import AppKit

struct FileRowView: View {
    let url: URL
    let isProcessing: Bool
    let isSelected: Bool
    let onRemove: () -> Void
    let onSelect: () -> Void
    
    var body: some View {
        HStack(spacing: FrostTheme.Spacing.md) {
            ThumbnailView(url: url)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(url.lastPathComponent)
                    .font(.bodyMedium)
                    .fontWeight(.semibold)
                    .lineLimit(1)
                
                Text(formatSize(url))
                    .font(.tagCaption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            if isProcessing {
                ProgressView()
                    .controlSize(.small)
            } else {
                HStack(spacing: 6) {
                    Button(action: {
                        QuickLookComparisonManager.shared.showPreview(url: url)
                    }) {
                        Image(systemName: "eye.fill")
                            .font(.system(size: 13))
                            .foregroundStyle(Color.secondary.opacity(0.8))
                    }
                    .frostButton()
                    .help("Preview file (Spacebar)")

                    Button(action: onRemove) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 16))
                            .foregroundStyle(Color.secondary.opacity(0.6))
                    }
                    .buttonStyle(.plain)
                    .help("Remove from queue (Delete)")
                }
            }
        }
        .frostCard(isSelected: isSelected, cornerRadius: FrostTheme.CornerRadius.medium, padding: 10)
        .contentShape(Rectangle())
        .onTapGesture(count: 2) {
            QuickLookComparisonManager.shared.showPreview(url: url)
        }
        .onTapGesture {
            onSelect()
        }
        .onDrag {
            return NSItemProvider(contentsOf: url) ?? NSItemProvider()
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(url.lastPathComponent), size \(formatSize(url))")
        .accessibilityHint("Double click or press Spacebar to preview. Press Delete to remove.")
    }
    
    private func formatSize(_ url: URL) -> String {
        guard let size = try? FileManager.default.attributesOfItem(atPath: url.path)[.size] as? Int64 else { return "?" }
        let bcf = ByteCountFormatter()
        bcf.allowedUnits = [.useAll]
        bcf.countStyle = .file
        return bcf.string(fromByteCount: size)
    }
}
