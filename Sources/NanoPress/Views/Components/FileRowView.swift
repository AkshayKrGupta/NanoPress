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
                Button(action: onRemove) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(Color.secondary.opacity(0.6))
                }
                .buttonStyle(.plain)
                .help("Remove from queue")
            }
        }
        .frostCard(isSelected: isSelected, cornerRadius: FrostTheme.CornerRadius.medium, padding: 10)
        .contentShape(Rectangle())
        .onTapGesture {
            onSelect()
        }
        .onDrag {
            return NSItemProvider(contentsOf: url) ?? NSItemProvider()
        }
    }
    
    private func formatSize(_ url: URL) -> String {
        guard let size = try? FileManager.default.attributesOfItem(atPath: url.path)[.size] as? Int64 else { return "?" }
        let bcf = ByteCountFormatter()
        bcf.allowedUnits = [.useAll]
        bcf.countStyle = .file
        return bcf.string(fromByteCount: size)
    }
}
