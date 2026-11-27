//
//  Components.swift
//  NanoPress
//
//  Created by Akshay Kumar Gupta on 16/12/25.
//  Copyright © 2025 Akshay Kumar Gupta. All rights reserved.
//

import SwiftUI
import AppKit
import Quartz

// MARK: - Visual Effect View

struct VisualEffectView: NSViewRepresentable {
    var material: NSVisualEffectView.Material
    var blendingMode: NSVisualEffectView.BlendingMode

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
    }
}

// MARK: - Compression Preset Button

struct PresetButton: View {
    let title: String
    let subtitle: String
    let value: Double
    @Binding var currentValue: Double
    @Environment(\.colorScheme) var colorScheme
    
    var isSelected: Bool {
        abs(currentValue - value) < 0.01
    }
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                currentValue = value
            }
        }) {
            VStack(spacing: 2) {
                Text(title)
                    .font(.bodyMedium)
                    .fontWeight(isSelected ? .bold : .medium)
                Text(subtitle)
                    .font(.tagCaption)
                    .foregroundStyle(isSelected ? Color.white.opacity(0.9) : Color.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(
                Group {
                    if isSelected {
                        FrostTheme.accentGradient
                    } else {
                        LinearGradient(
                            colors: [
                                colorScheme == .dark ? Color.white.opacity(0.08) : Color.white.opacity(0.6),
                                colorScheme == .dark ? Color.white.opacity(0.04) : Color.white.opacity(0.3)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    }
                }
            )
            .foregroundStyle(isSelected ? Color.white : Color.primary)
            .cornerRadius(FrostTheme.CornerRadius.small)
            .overlay(
                RoundedRectangle(cornerRadius: FrostTheme.CornerRadius.small)
                    .strokeBorder(
                        isSelected ?
                            Color.white.opacity(0.3) :
                            (colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.08)),
                        lineWidth: 1
                    )
            )
            .shadow(
                color: isSelected ? FrostTheme.Colors.brand.opacity(0.35) : .clear,
                radius: 6,
                y: 2
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Quick Look Comparison Window Manager

class QuickLookComparisonManager {
    static let shared = QuickLookComparisonManager()
    
    func showPreview(url: URL) {
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 800, height: 580),
            styleMask: [.titled, .closable, .resizable],
            backing: .buffered,
            defer: false
        )
        panel.title = "\(url.lastPathComponent) — Quick Look"
        panel.isReleasedWhenClosed = false
        panel.center()
        
        let container = NSStackView()
        container.orientation = .vertical
        container.spacing = 8
        container.edgeInsets = NSEdgeInsets(top: 12, left: 16, bottom: 16, right: 16)
        
        let headerLabel = NSTextField(labelWithString: "\(url.lastPathComponent) (\(formatFileSize(url)))")
        headerLabel.alignment = .center
        headerLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        container.addArrangedSubview(headerLabel)
        
        if let previewView = QLPreviewView(frame: .zero, style: .normal) {
            previewView.previewItem = url as QLPreviewItem
            container.addArrangedSubview(previewView)
        }
        
        panel.contentView = container
        panel.makeKeyAndOrderFront(nil)
    }

    func showComparison(original: URL, compressed: URL) {
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 840, height: 620),
            styleMask: [.titled, .closable, .resizable],
            backing: .buffered,
            defer: false
        )
        
        panel.title = "Before & After Comparison — NanoPress"
        panel.isReleasedWhenClosed = false
        panel.center()
        
        let splitView = NSSplitView()
        splitView.isVertical = true
        splitView.dividerStyle = .thin
        
        let originalView = QLPreviewView(frame: .zero, style: .normal)
        originalView?.previewItem = original as QLPreviewItem
        
        let compressedView = QLPreviewView(frame: .zero, style: .normal)
        compressedView?.previewItem = compressed as QLPreviewItem
        
        let originalContainer = NSStackView()
        originalContainer.orientation = .vertical
        let originalLabel = NSTextField(labelWithString: "Original (\(formatFileSize(original)))")
        originalLabel.alignment = .center
        originalLabel.font = .systemFont(ofSize: 12, weight: .semibold)
        originalContainer.addArrangedSubview(originalLabel)
        if let originalView = originalView {
            originalContainer.addArrangedSubview(originalView)
        }
        
        let compressedContainer = NSStackView()
        compressedContainer.orientation = .vertical
        let compressedLabel = NSTextField(labelWithString: "Optimized (\(formatFileSize(compressed)))")
        compressedLabel.alignment = .center
        compressedLabel.font = .systemFont(ofSize: 12, weight: .semibold)
        compressedContainer.addArrangedSubview(compressedLabel)
        if let compressedView = compressedView {
            compressedContainer.addArrangedSubview(compressedView)
        }
        
        splitView.addArrangedSubview(originalContainer)
        splitView.addArrangedSubview(compressedContainer)
        
        panel.contentView = splitView
        panel.makeKeyAndOrderFront(nil)
    }
    
    private func formatFileSize(_ url: URL) -> String {
        guard let size = try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize else {
            return "Unknown"
        }
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useAll]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(size))
    }
}
