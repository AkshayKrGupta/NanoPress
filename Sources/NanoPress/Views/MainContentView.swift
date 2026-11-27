//
//  MainContentView.swift
//  NanoPress
//
//  Created by Akshay Kumar Gupta on 16/12/25.
//  Copyright © 2025 Akshay Kumar Gupta. All rights reserved.
//

import SwiftUI
import AppKit

struct MainContentView: View {
    @ObservedObject var viewModel: ContentViewModel
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ZStack(alignment: .top) {
            // Adaptive Frost Canvas Background
            Group {
                if colorScheme == .dark {
                    FrostTheme.darkBackgroundGradient
                } else {
                    FrostTheme.backgroundGradient
                }
            }
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Frosted Top Header & Toolbar
                HStack(spacing: FrostTheme.Spacing.md) {
                    AppIconLoader(size: 34)
                    
                    VStack(alignment: .leading, spacing: 1) {
                        Text("NanoPress")
                            .font(.viewHeader)
                            .gradientForeground()
                        
                        Text("Privacy-First Compression")
                            .font(.tagCaption)
                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer()
                    
                    // Quick Action Buttons
                    HStack(spacing: 8) {
                        if !viewModel.skippedItems.isEmpty {
                            Button(action: { viewModel.showSkippedFilesSheet = true }) {
                                HStack(spacing: 4) {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .foregroundStyle(FrostTheme.Colors.warning)
                                    Text("Skipped (\(viewModel.skippedItems.count))")
                                }
                                .font(.tagCaption)
                            }
                            .frostButton()
                            .help("Inspect skipped files & warnings")
                        }
                        
                        Button(action: { viewModel.showUserGuide = true }) {
                            HStack(spacing: 4) {
                                Image(systemName: "questionmark.circle.fill")
                                Text("Guide")
                            }
                            .font(.tagCaption)
                        }
                        .frostButton()
                        
                        if !viewModel.pendingFiles.isEmpty && !viewModel.compressor.isProcessing {
                            Button(action: viewModel.selectFiles) {
                                HStack(spacing: 4) {
                                    Image(systemName: "plus")
                                    Text("Add Files")
                                }
                                .font(.tagCaption)
                            }
                            .frostButton()
                            
                            Button(action: {
                                withAnimation {
                                    viewModel.pendingFiles.removeAll()
                                    viewModel.selectedFiles.removeAll()
                                }
                            }) {
                                HStack(spacing: 4) {
                                    Image(systemName: "trash")
                                    Text("Clear")
                                }
                                .font(.tagCaption)
                            }
                            .frostButton()
                        }
                    }
                }
                .padding(.horizontal, FrostTheme.Spacing.xl)
                .padding(.vertical, FrostTheme.Spacing.md)
                .background(.ultraThinMaterial)
                
                Divider()
                
                // Content Switcher
                if !viewModel.compressor.completedResults.isEmpty && !viewModel.compressor.isProcessing {
                    // Completed View
                    completedResultsView
                        .transition(.opacity)
                } else if viewModel.pendingFiles.isEmpty {
                    // Empty Dashboard View
                    EmptyStateView(isDraggingOver: viewModel.isDraggingOver, onBrowse: viewModel.selectFiles)
                        .frame(maxHeight: .infinity)
                        .transition(.opacity)
                } else {
                    // Queued Files View
                    queuedFilesView
                        .transition(.opacity)
                }
                
                // Bottom Status Bar
                StatusBarView(
                    progress: viewModel.compressor.progress,
                    statusMessage: viewModel.compressor.statusMessage,
                    completedCount: viewModel.compressor.completedCount,
                    totalCount: viewModel.pendingFiles.count,
                    totalSpaceSaved: viewModel.totalSpaceSaved,
                    skippedCount: viewModel.skippedItems.count,
                    onInspectSkipped: {
                        viewModel.showSkippedFilesSheet = true
                    }
                )
            }
            
            // Toast Notification Banner
            if viewModel.showNotification {
                VStack {
                    HStack(spacing: 12) {
                        Image(systemName: viewModel.isErrorNotification ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                            .foregroundStyle(viewModel.isErrorNotification ? FrostTheme.Colors.destructive : FrostTheme.Colors.success)
                            .font(.system(size: 18, weight: .bold))
                        
                        Text(viewModel.notificationMessage)
                            .font(.bodyMedium)
                            
                        Spacer()
                        
                        if !viewModel.isErrorNotification && !viewModel.compressor.completedResults.isEmpty {
                            Button("Show in Finder") {
                                let urls = viewModel.compressor.completedResults.map { $0.destinationURL }
                                if !urls.isEmpty {
                                    NSWorkspace.shared.activateFileViewerSelecting(urls)
                                }
                            }
                            .font(.tagCaption)
                            .frostButton(isProminent: true)
                        }
                    }
                    .frostCard(cornerRadius: FrostTheme.CornerRadius.medium, padding: 12)
                    .frame(maxWidth: 460)
                    .padding(.top, FrostTheme.Spacing.lg)
                    
                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .zIndex(100)
            }
        }
        .sheet(isPresented: $viewModel.showUserGuide) {
            UserGuideView()
        }
        .sheet(isPresented: $viewModel.showSkippedFilesSheet) {
            SkippedFilesInspectorView(viewModel: viewModel)
        }
        .onDrop(of: [.fileURL], isTargeted: $viewModel.isDraggingOver) { providers in
            viewModel.handleDrop(providers: providers)
            return true
        }
        .onAppear {
            NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
                viewModel.handleKeyCommand(event.characters ?? "", modifiers: event.modifierFlags)
                return event
            }
        }
        .onChange(of: viewModel.compressor.isProcessing) { _, newValue in
            if !newValue && !viewModel.compressor.completedResults.isEmpty {
                let savings = viewModel.compressor.completedResults.reduce(0) { $0 + ($1.originalSize - $1.newSize) }
                let mbSaved = String(format: "%.1f MB", Double(max(0, savings)) / 1024.0 / 1024.0)
                viewModel.showSuccess(message: "Batch Complete! Reclaimed \(mbSaved) disk space.")
                
                // Audio and Dock feedback (TwinPixCleaner Parity)
                NSSound(named: "Glass")?.play()
                if !NSApplication.shared.isActive {
                    NSApp.requestUserAttention(.informationalRequest)
                }
            }
        }
    }
    
    // MARK: - Completed Results Subview
    
    private var completedResultsView: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Compression Complete")
                        .font(.sectionTitle)
                    let totalSaved = viewModel.compressor.completedResults.reduce(0) { $0 + ($1.originalSize - $1.newSize) }
                    let mbSaved = String(format: "%.1f MB", Double(max(0, totalSaved)) / 1024.0 / 1024.0)
                    Text("Processed \(viewModel.compressor.completedResults.count) files • Saved \(mbSaved)")
                        .font(.secondarySubhead)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(.horizontal, FrostTheme.Spacing.xl)
            .padding(.vertical, FrostTheme.Spacing.md)
            
            ScrollView {
                LazyVStack(spacing: FrostTheme.Spacing.sm) {
                    ForEach(viewModel.compressor.completedResults, id: \.self) { result in
                        CompletedFileRowView(result: result)
                            .transition(.opacity)
                    }
                }
                .padding(.horizontal, FrostTheme.Spacing.xl)
                .padding(.bottom, FrostTheme.Spacing.lg)
            }
            
            Divider()
            
            HStack {
                Button(action: {
                    let urls = viewModel.compressor.completedResults.map { $0.destinationURL }
                    if !urls.isEmpty {
                        NSWorkspace.shared.activateFileViewerSelecting(urls)
                    }
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "folder.fill")
                        Text("Show in Finder")
                    }
                    .font(.bodyMedium)
                }
                .frostButton()
                
                Spacer()
                
                Button(action: {
                    viewModel.clearCompleted()
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle.fill")
                        Text("Done / New Batch")
                    }
                    .font(.bodyMedium)
                }
                .frostButton(isProminent: true)
            }
            .padding(.horizontal, FrostTheme.Spacing.xl)
            .padding(.vertical, FrostTheme.Spacing.md)
            .background(.ultraThinMaterial)
        }
    }
    
    // MARK: - Queued Files Subview
    
    private var queuedFilesView: some View {
        VStack(spacing: 0) {
            ScrollView {
                LazyVStack(spacing: FrostTheme.Spacing.sm) {
                    ForEach(viewModel.pendingFiles, id: \.self) { url in
                        FileRowView(
                            url: url,
                            isProcessing: viewModel.compressor.currentProcessingURL == url,
                            isSelected: viewModel.selectedFiles.contains(url),
                            onRemove: {
                                withAnimation {
                                    viewModel.removeFile(url)
                                }
                            },
                            onSelect: {
                                let modifiers = NSEvent.modifierFlags
                                viewModel.toggleFileSelection(url, modifiers: modifiers)
                            }
                        )
                        .transition(.scale.combined(with: .opacity))
                    }
                    
                    Button(action: viewModel.selectFiles) {
                        HStack(spacing: 6) {
                            Image(systemName: "plus.circle.fill")
                            Text("Add More Files")
                        }
                        .font(.bodyMedium)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, FrostTheme.Spacing.md)
                        .background(
                            RoundedRectangle(cornerRadius: FrostTheme.CornerRadius.small)
                                .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [6]))
                                .foregroundStyle(Color.secondary.opacity(0.35))
                        )
                    }
                    .buttonStyle(.plain)
                    .padding(.top, FrostTheme.Spacing.sm)
                }
                .padding(.horizontal, FrostTheme.Spacing.xl)
                .padding(.vertical, FrostTheme.Spacing.md)
            }
            
            Divider()
            
            HStack {
                Text("\(viewModel.pendingFiles.count) file(s) queued")
                    .font(.secondarySubhead)
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                if !viewModel.compressor.isProcessing {
                    Button(action: viewModel.startCompression) {
                        HStack(spacing: 6) {
                            Image(systemName: "bolt.fill")
                            Text("Start Compression (⌘R)")
                        }
                        .font(.bodyMedium)
                    }
                    .frostButton(isProminent: true)
                } else {
                    Button(action: {
                        viewModel.compressor.cancelCompression()
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "xmark.circle.fill")
                            Text("Cancel")
                        }
                        .font(.bodyMedium)
                    }
                    .frostButton(isProminent: false)
                }
            }
            .padding(.horizontal, FrostTheme.Spacing.xl)
            .padding(.vertical, FrostTheme.Spacing.md)
            .background(.ultraThinMaterial)
        }
    }
}
