//
//  SidebarView.swift
//  NanoPress
//
//  Created by Akshay Kumar Gupta on 16/12/25.
//  Copyright © 2025 Akshay Kumar Gupta. All rights reserved.
//

import SwiftUI

struct SidebarView: View {
    @ObservedObject var viewModel: ContentViewModel
    
    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: FrostTheme.Spacing.lg) {
                    
                    // Section 1: Image Compression
                    VStack(alignment: .leading, spacing: FrostTheme.Spacing.sm) {
                        Label("Image Quality", systemImage: "photo.stack.fill")
                            .font(.sectionTitle)
                            .foregroundStyle(FrostTheme.Colors.brand)
                        
                        // Preset Chips
                        HStack(spacing: 6) {
                            PresetButton(title: "Low", subtitle: "50%", value: 0.5,
                                         currentValue: $viewModel.compressor.compressionQuality)
                            PresetButton(title: "Medium", subtitle: "75%", value: 0.75,
                                         currentValue: $viewModel.compressor.compressionQuality)
                            PresetButton(title: "High", subtitle: "90%", value: 0.9,
                                         currentValue: $viewModel.compressor.compressionQuality)
                        }
                        
                        // Custom Slider
                        VStack(spacing: 4) {
                            HStack {
                                Text("Custom Slider")
                                    .font(.tagCaption)
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Text("\(Int(viewModel.compressor.compressionQuality * 100))%")
                                    .font(.tagCaption)
                                    .fontWeight(.bold)
                                    .foregroundStyle(FrostTheme.Colors.brand)
                            }
                            
                            Slider(value: $viewModel.compressor.compressionQuality, in: 0.05...1.0)
                                .tint(FrostTheme.Colors.brand)
                            
                            HStack {
                                Text("Smaller size")
                                Spacer()
                                Text("Higher quality")
                            }
                            .font(.system(size: 9))
                            .foregroundStyle(.tertiary)
                        }
                        .padding(.top, 4)
                    }
                    .frostCard(cornerRadius: FrostTheme.CornerRadius.medium, padding: 12)
                    
                    // Section 2: PDF Mode
                    VStack(alignment: .leading, spacing: FrostTheme.Spacing.sm) {
                        Label("PDF Mode", systemImage: "doc.text.fill")
                            .font(.sectionTitle)
                            .foregroundStyle(FrostTheme.Colors.brand)
                        
                        Picker("", selection: $viewModel.compressor.pdfCompressionMode) {
                            ForEach(PDFCompressionMode.allCases) { mode in
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(mode.rawValue)
                                        .font(.bodyMedium)
                                    Text(mode.description)
                                        .font(.tagCaption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)
                                }
                                .tag(mode)
                            }
                        }
                        .pickerStyle(.radioGroup)
                        .labelsHidden()
                    }
                    .frostCard(cornerRadius: FrostTheme.CornerRadius.medium, padding: 12)
                    
                    // Section 3: Output Location
                    VStack(alignment: .leading, spacing: FrostTheme.Spacing.sm) {
                        Label("Output Location", systemImage: "folder.badge.gearshape")
                            .font(.sectionTitle)
                            .foregroundStyle(FrostTheme.Colors.brand)
                        
                        Picker("", selection: $viewModel.compressor.outputMode) {
                            ForEach(OutputLocationMode.allCases) { mode in
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(mode.rawValue)
                                        .font(.bodyMedium)
                                    Text(mode.description)
                                        .font(.tagCaption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)
                                }
                                .tag(mode)
                            }
                        }
                        .pickerStyle(.radioGroup)
                        .labelsHidden()
                        
                        if viewModel.compressor.outputMode == .customFolder {
                            VStack(alignment: .leading, spacing: 6) {
                                if let customFolder = viewModel.compressor.customOutputFolderURL {
                                    Text(customFolder.path)
                                        .font(.system(size: 10, design: .monospaced))
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                        .truncationMode(.middle)
                                } else {
                                    Text("No folder selected (will save in original folder)")
                                        .font(.tagCaption)
                                        .foregroundStyle(.tertiary)
                                }
                                
                                Button(action: viewModel.chooseCustomOutputFolder) {
                                    HStack(spacing: 4) {
                                        Image(systemName: "folder.fill")
                                        Text("Choose Folder...")
                                    }
                                    .font(.tagCaption)
                                }
                                .frostButton()
                            }
                            .padding(.top, 4)
                        }
                    }
                    .frostCard(cornerRadius: FrostTheme.CornerRadius.medium, padding: 12)
                    
                    // Section 4: Safety Net (TwinPixCleaner Parity)
                    VStack(alignment: .leading, spacing: FrostTheme.Spacing.sm) {
                        Label("Safety & Privacy", systemImage: "shield.lefthalf.filled")
                            .font(.sectionTitle)
                            .foregroundStyle(FrostTheme.Colors.brand)
                        
                        Toggle(isOn: $viewModel.safeBackupToTrash) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Safe Backup to Trash")
                                    .font(.bodyMedium)
                                    .fontWeight(.medium)
                                Text("Moves overwritten files safely to System Trash with Undo support")
                                    .font(.tagCaption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .toggleStyle(.switch)
                        .tint(FrostTheme.Colors.brand)
                    }
                    .frostCard(cornerRadius: FrostTheme.CornerRadius.medium, padding: 12)
                    
                    // Section 4: Reclaimed Storage Dashboard
                    if viewModel.totalSpaceSaved > 0 {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Storage Reclaimed", systemImage: "sparkles")
                                .font(.sectionTitle)
                                .foregroundStyle(FrostTheme.Colors.success)
                            
                            HStack(alignment: .firstTextBaseline) {
                                Text(formatBytes(viewModel.totalSpaceSaved))
                                    .font(.system(size: 20, weight: .bold, design: .rounded))
                                    .foregroundStyle(FrostTheme.Colors.success)
                                
                                Spacer()
                                
                                Text("-\(viewModel.overallSavingPercentage)%")
                                    .font(.tagCaption)
                                    .fontWeight(.bold)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(FrostTheme.Colors.success.opacity(0.15))
                                    .foregroundStyle(FrostTheme.Colors.success)
                                    .cornerRadius(4)
                            }
                            
                            if !viewModel.skippedItems.isEmpty {
                                Button(action: { viewModel.showSkippedFilesSheet = true }) {
                                    HStack(spacing: 4) {
                                        Image(systemName: "exclamationmark.triangle.fill")
                                            .font(.system(size: 10))
                                        Text("Inspect \(viewModel.skippedItems.count) Skipped Files")
                                            .font(.tagCaption)
                                    }
                                    .foregroundStyle(FrostTheme.Colors.warning)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .frostCard(cornerRadius: FrostTheme.CornerRadius.medium, padding: 12)
                        .transition(.scale.combined(with: .opacity))
                    }
                    
                    // Section 5: Appearance
                    VStack(alignment: .leading, spacing: FrostTheme.Spacing.sm) {
                        Label("Appearance", systemImage: "paintpalette.fill")
                            .font(.sectionTitle)
                            .foregroundStyle(FrostTheme.Colors.brand)
                        
                        HStack(spacing: 8) {
                            ForEach(AppTheme.allCases) { theme in
                                Button(action: {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                        viewModel.selectedTheme = theme
                                    }
                                }) {
                                    HStack(spacing: 4) {
                                        Image(systemName: viewModel.themeIcon(for: theme))
                                        Text(theme.rawValue)
                                    }
                                    .font(.tagCaption)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 6)
                                    .background(
                                        viewModel.selectedTheme == theme ?
                                            AnyShapeStyle(FrostTheme.accentGradient) :
                                            AnyShapeStyle(Color.secondary.opacity(0.12))
                                    )
                                    .foregroundStyle(viewModel.selectedTheme == theme ? Color.white : Color.primary)
                                    .cornerRadius(FrostTheme.CornerRadius.small)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .frostCard(cornerRadius: FrostTheme.CornerRadius.medium, padding: 12)
                }
                .padding(FrostTheme.Spacing.md)
            }
            
            // Footer Section
            SidebarFooterView()
        }
    }
    
    private func formatBytes(_ bytes: Int64) -> String {
        let bcf = ByteCountFormatter()
        bcf.allowedUnits = [.useAll]
        bcf.countStyle = .file
        return bcf.string(fromByteCount: bytes)
    }
}
