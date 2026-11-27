//
//  EmptyStateView.swift
//  NanoPress
//
//  Created by Akshay Kumar Gupta on 16/12/25.
//  Copyright © 2025 Akshay Kumar Gupta. All rights reserved.
//

import SwiftUI
import AppKit

struct EmptyStateView: View {
    var isDraggingOver: Bool
    var onBrowse: () -> Void
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    
    var body: some View {
        ScrollView {
            VStack(spacing: FrostTheme.Spacing.xl) {
                
                // Hero Branding
                VStack(spacing: 8) {
                    ZStack {
                        // Ambient glow ring
                        Circle()
                            .fill(FrostTheme.accentGradient)
                            .frame(width: 88, height: 88)
                            .blur(radius: 20)
                            .opacity(reduceMotion ? 0.2 : 0.4)
                        
                        AppIconLoader(size: 80)
                    }
                    .padding(.top, FrostTheme.Spacing.md)
                    
                    Text("NanoPress")
                        .font(.heroTitle)
                        .gradientForeground()
                    
                    Text("Lightning-fast, privacy-first file compression for macOS")
                        .font(.bodyMedium)
                        .foregroundStyle(.secondary)
                }
                
                // Dropzone Target
                ZStack {
                    RoundedRectangle(cornerRadius: FrostTheme.CornerRadius.card)
                        .strokeBorder(
                            isDraggingOver ?
                                AnyShapeStyle(FrostTheme.accentGradient) :
                                AnyShapeStyle(Color.secondary.opacity(0.35)),
                            style: StrokeStyle(lineWidth: isDraggingOver ? 3 : 2, dash: [10, 6])
                        )
                        .background(
                            RoundedRectangle(cornerRadius: FrostTheme.CornerRadius.card)
                                .fill(isDraggingOver ? FrostTheme.Colors.brand.opacity(0.12) : Color.clear)
                        )
                        .frame(maxWidth: 580, minHeight: 180)
                        .scaleEffect(isDraggingOver && !reduceMotion ? 1.02 : 1.0)
                        .animation(reduceMotion ? .none : .spring(response: 0.3, dampingFraction: 0.6), value: isDraggingOver)
                    
                    VStack(spacing: FrostTheme.Spacing.md) {
                        Image(systemName: isDraggingOver ? "arrow.down.circle.fill" : "square.and.arrow.down.fill")
                            .font(.system(size: 40))
                            .foregroundStyle(isDraggingOver ? FrostTheme.Colors.brand : .secondary)
                            .scaleEffect(isDraggingOver && !reduceMotion ? 1.15 : 1.0)
                            .animation(reduceMotion ? .none : .spring(response: 0.3, dampingFraction: 0.6), value: isDraggingOver)
                        
                        VStack(spacing: 4) {
                            Text(isDraggingOver ? "Release to Compress" : "Drag and Drop Files Here")
                                .font(.sectionTitle)
                            
                            Text("Supports JPG, PNG, HEIC, TIFF, and PDF")
                                .font(.secondarySubhead)
                                .foregroundStyle(.secondary)
                        }
                        
                        Button(action: onBrowse) {
                            HStack(spacing: 6) {
                                Image(systemName: "plus.circle.fill")
                                Text("Browse Files...")
                            }
                            .font(.bodyMedium)
                        }
                        .frostButton(isProminent: true)
                        .keyboardShortcut("o", modifiers: .command)
                        .accessibilityLabel("Browse files to compress")
                        .accessibilityHint("Opens a file picker dialog")
                    }
                    .padding(FrostTheme.Spacing.lg)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("File drop zone. Drag and drop images or PDFs here, or click Browse Files.")
                
                // 4 Feature Cards (2x2 Grid)
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: FrostTheme.Spacing.md) {
                    FeatureHighlightCard(
                        icon: "lock.shield.fill",
                        title: "100% Privacy First",
                        subtitle: "All compression happens locally on your Mac. Zero cloud uploads."
                    )
                    FeatureHighlightCard(
                        icon: "bolt.fill",
                        title: "Parallel Concurrency",
                        subtitle: "Batch process hundreds of files concurrently with Swift Actors."
                    )
                    FeatureHighlightCard(
                        icon: "slider.horizontal.3",
                        title: "Smart Quality Presets",
                        subtitle: "One-click 50%, 75%, 90% presets or granular custom controls."
                    )
                    FeatureHighlightCard(
                        icon: "doc.text.image.fill",
                        title: "PDF & Image Engine",
                        subtitle: "Hardware-accelerated ImageIO & PDFKit optimization."
                    )
                }
                .frame(maxWidth: 580)
                .padding(.bottom, FrostTheme.Spacing.xl)
            }
            .padding(.horizontal, FrostTheme.Spacing.xl)
        }
    }
}

// MARK: - Feature Highlight Card

private struct FeatureHighlightCard: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(FrostTheme.accentGradient)
                    .frame(width: 32, height: 32)
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.bodyMedium)
                    .fontWeight(.semibold)
                Text(subtitle)
                    .font(.tagCaption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .frostCard(cornerRadius: FrostTheme.CornerRadius.medium, padding: 12)
    }
}
