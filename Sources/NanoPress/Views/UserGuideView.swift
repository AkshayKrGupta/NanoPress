//
//  UserGuideView.swift
//  NanoPress
//
//  Created by Akshay Kumar Gupta on 19/09/26.
//  Copyright © 2026 Akshay Kumar Gupta. All rights reserved.
//

import SwiftUI

public struct UserGuideView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTab: GuideTab = .gettingStarted
    
    enum GuideTab: String, CaseIterable, Identifiable {
        case gettingStarted = "Getting Started"
        case imageOptimization = "Images"
        case pdfOptimization = "PDFs"
        case shortcuts = "Shortcuts"
        case privacy = "Privacy"
        
        var id: String { rawValue }
        
        var icon: String {
            switch self {
            case .gettingStarted: return "sparkles"
            case .imageOptimization: return "photo.stack"
            case .pdfOptimization: return "doc.text.fill"
            case .shortcuts: return "command"
            case .privacy: return "lock.shield.fill"
            }
        }
    }
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                HStack(spacing: 10) {
                    AppIconLoader(size: 32)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("NanoPress User Guide")
                            .font(.viewHeader)
                        Text("Everything you need to know about lightning-fast compression")
                            .font(.tagCaption)
                            .foregroundStyle(.secondary)
                    }
                }
                
                Spacer()
                
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, FrostTheme.Spacing.xl)
            .padding(.vertical, FrostTheme.Spacing.lg)
            .background(.ultraThinMaterial)
            
            Divider()
            
            // Tab Selector
            HStack(spacing: 8) {
                ForEach(GuideTab.allCases) { tab in
                    Button(action: { selectedTab = tab }) {
                        HStack(spacing: 6) {
                            Image(systemName: tab.icon)
                            Text(tab.rawValue)
                        }
                        .font(.bodyMedium)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(
                            selectedTab == tab ?
                                AnyShapeStyle(FrostTheme.accentGradient) :
                                AnyShapeStyle(Color.clear)
                        )
                        .foregroundStyle(selectedTab == tab ? Color.white : Color.primary)
                        .cornerRadius(FrostTheme.CornerRadius.small)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, FrostTheme.Spacing.lg)
            .padding(.vertical, FrostTheme.Spacing.md)
            
            Divider()
            
            // Tab Content
            ScrollView {
                VStack(alignment: .leading, spacing: FrostTheme.Spacing.lg) {
                    switch selectedTab {
                    case .gettingStarted:
                        gettingStartedSection
                    case .imageOptimization:
                        imageOptimizationSection
                    case .pdfOptimization:
                        pdfOptimizationSection
                    case .shortcuts:
                        shortcutsSection
                    case .privacy:
                        privacySection
                    }
                }
                .padding(FrostTheme.Spacing.xl)
            }
            
            Divider()
            
            // Footer
            HStack {
                Text("NanoPress v1.0.0 • Made with ❤️ by Akshay Kumar Gupta")
                    .font(.tagCaption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Done") {
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
            }
            .padding(.horizontal, FrostTheme.Spacing.xl)
            .padding(.vertical, FrostTheme.Spacing.md)
            .background(.ultraThinMaterial)
        }
        .frame(width: 680, height: 520)
    }
    
    // MARK: - Sections
    
    private var gettingStartedSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            GuideCard(
                title: "1. Drag & Drop Files",
                description: "Simply drag any image (JPG, PNG, HEIC, TIFF) or PDF directly onto the NanoPress window.",
                icon: "arrow.down.doc.fill"
            )
            GuideCard(
                title: "2. Choose Your Preset",
                description: "Select from Low (50%), Medium (75%), or High (90%) image presets, or fine-tune with the custom slider in the sidebar.",
                icon: "slider.horizontal.3"
            )
            GuideCard(
                title: "3. Press Start Compression (⌘R)",
                description: "Click 'Start Compression' or press ⌘R. NanoPress processes files in parallel using hardware-accelerated Apple Silicon / Intel cores.",
                icon: "bolt.badge.clock.fill"
            )
        }
    }
    
    private var imageOptimizationSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Image Compression Modes")
                .font(.sectionTitle)
            
            GuideCard(
                title: "Medium 75% (Recommended)",
                description: "Delivers maximum size reduction with zero perceptible quality degradation for web assets and email.",
                icon: "sparkles"
            )
            GuideCard(
                title: "High 90% (Lossless-Like)",
                description: "Retains absolute color accuracy and high-frequency edge sharpness for photography and print.",
                icon: "camera.fill"
            )
            GuideCard(
                title: "Low 50% (Max Compression)",
                description: "Ultra-compact compression ideal for quick thumbnails, internal drafts, and bandwidth-constrained sharing.",
                icon: "arrow.down.circle.fill"
            )
        }
    }
    
    private var pdfOptimizationSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("PDF Optimization Strategies")
                .font(.sectionTitle)
            
            GuideCard(
                title: "Standard Mode",
                description: "Preserves vector lines, text layers, selectable fonts, and bookmarks while optimizing raster image DPI.",
                icon: "doc.text.fill"
            )
            GuideCard(
                title: "Aggressive Mode",
                description: "Re-encodes embedded image streams and strips redundant metadata for maximum reduction of scanned reports.",
                icon: "flame.fill"
            )
        }
    }
    
    private var shortcutsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Keyboard Shortcuts")
                .font(.sectionTitle)
            
            ShortcutRow(shortcut: "⌘ + N", action: "Start new compression session")
            ShortcutRow(shortcut: "⌘ + O", action: "Browse and add files")
            ShortcutRow(shortcut: "⌘ + R / ⏎", action: "Start compression queue")
            ShortcutRow(shortcut: "Space", action: "Quick Look preview")
            ShortcutRow(shortcut: "⌘ + A", action: "Select all files in queue")
            ShortcutRow(shortcut: "Delete / ⌫", action: "Remove selected items")
            ShortcutRow(shortcut: "⌘ + Z", action: "Undo file removal")
            ShortcutRow(shortcut: "⌘ + ?", action: "Open this User Guide")
            ShortcutRow(shortcut: "⌘ + W", action: "Close window")
            ShortcutRow(shortcut: "⌘ + Q", action: "Quit NanoPress")
        }
    }
    
    private var privacySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Privacy-First Guarantee")
                .font(.sectionTitle)
            
            GuideCard(
                title: "100% On-Device Processing",
                description: "All files remain on your local disk. No image or document is ever uploaded to any cloud server or third-party service.",
                icon: "lock.shield.fill"
            )
            GuideCard(
                title: "Zero Analytics & Telemetry",
                description: "NanoPress contains zero tracking libraries or telemetry SDKs. We do not track your usage or file contents.",
                icon: "eye.slash.fill"
            )
        }
    }
}

// MARK: - Helper Views

private struct GuideCard: View {
    let title: String
    let description: String
    let icon: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                Circle()
                    .fill(FrostTheme.accentGradient)
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.bodyMedium)
                    .fontWeight(.semibold)
                Text(description)
                    .font(.secondarySubhead)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
        }
        .frostCard(padding: 12)
    }
}

private struct ShortcutRow: View {
    let shortcut: String
    let action: String
    
    var body: some View {
        HStack {
            Text(action)
                .font(.bodyMedium)
            Spacer()
            Text(shortcut)
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(.ultraThinMaterial)
                .cornerRadius(6)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .strokeBorder(Color.secondary.opacity(0.3), lineWidth: 1)
                )
        }
        .padding(.vertical, 4)
    }
}
