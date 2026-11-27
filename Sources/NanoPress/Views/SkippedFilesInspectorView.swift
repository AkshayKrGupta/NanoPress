//
//  SkippedFilesInspectorView.swift
//  NanoPress
//
//  Created by Akshay Kumar Gupta on 19/09/26.
//  Copyright © 2026 Akshay Kumar Gupta. All rights reserved.
//

import SwiftUI
import AppKit

public struct SkippedFilesInspectorView: View {
    @ObservedObject var viewModel: ContentViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var searchText: String = ""
    @State private var copiedConfirmation: Bool = false
    
    public init(viewModel: ContentViewModel) {
        self.viewModel = viewModel
    }
    
    var filteredItems: [ContentViewModel.SkippedItem] {
        if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return viewModel.skippedItems
        }
        return viewModel.skippedItems.filter {
            $0.filename.localizedCaseInsensitiveContains(searchText) ||
            $0.reason.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    public var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .foregroundStyle(FrostTheme.Colors.warning)
                        .font(.system(size: 20))
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Skipped & Diagnostic Files")
                            .font(.sectionTitle)
                        Text("\(viewModel.skippedItems.count) item(s) skipped or reported during processing")
                            .font(.tagCaption)
                            .foregroundStyle(.secondary)
                    }
                }
                
                Spacer()
                
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(.ultraThinMaterial)
            
            Divider()
            
            // Search & Actions Toolbar
            HStack(spacing: 12) {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    TextField("Search skipped files...", text: $searchText)
                        .textFieldStyle(.plain)
                    if !searchText.isEmpty {
                        Button(action: { searchText = "" }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.primary.opacity(0.05))
                .cornerRadius(FrostTheme.CornerRadius.small)
                
                Button(action: copyReportToClipboard) {
                    HStack(spacing: 4) {
                        Image(systemName: copiedConfirmation ? "checkmark" : "doc.on.doc")
                        Text(copiedConfirmation ? "Copied!" : "Copy Report")
                    }
                    .font(.tagCaption)
                }
                .frostButton()
                
                if !viewModel.skippedItems.isEmpty {
                    Button(action: {
                        withAnimation {
                            viewModel.skippedItems.removeAll()
                        }
                    }) {
                        Text("Clear")
                            .font(.tagCaption)
                    }
                    .frostButton()
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(.regularMaterial)
            
            Divider()
            
            // Content List or Empty State
            if filteredItems.isEmpty {
                VStack(spacing: 12) {
                    Spacer()
                    Image(systemName: "checkmark.shield.fill")
                        .font(.system(size: 42))
                        .foregroundStyle(FrostTheme.Colors.success)
                    Text("No Skipped Files")
                        .font(.sectionTitle)
                    Text(viewModel.skippedItems.isEmpty ?
                         "All files in your queue have been processed without errors." :
                         "No items match your search filter.")
                        .font(.tagCaption)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(filteredItems) { item in
                        HStack(spacing: 12) {
                            Image(systemName: "doc.badge.gearshape")
                                .font(.system(size: 22))
                                .foregroundStyle(FrostTheme.Colors.warning)
                                .frame(width: 32)
                            
                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.filename)
                                    .font(.bodyMedium)
                                    .fontWeight(.semibold)
                                
                                Text(item.reason)
                                    .font(.tagCaption)
                                    .foregroundStyle(.secondary)
                                
                                Text(item.path)
                                    .font(.system(size: 9, design: .monospaced))
                                    .foregroundStyle(.tertiary)
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                            }
                            
                            Spacer()
                            
                            Text(item.timestamp, style: .time)
                                .font(.system(size: 10))
                                .foregroundStyle(.tertiary)
                        }
                        .padding(.vertical, 4)
                    }
                }
                .listStyle(.inset)
            }
            
            Divider()
            
            // Bottom Bar
            HStack {
                Text("NanoPress Transparent Diagnostics")
                    .font(.tagCaption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Done") {
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
                .tint(FrostTheme.Colors.brand)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(.ultraThinMaterial)
        }
        .frame(minWidth: 560, idealWidth: 620, minHeight: 400, idealHeight: 460)
    }
    
    private func copyReportToClipboard() {
        let report = viewModel.skippedItems.map { item in
            "[\(item.timestamp.formatted())] \(item.filename)\nReason: \(item.reason)\nPath: \(item.path)\n"
        }.joined(separator: "\n---\n\n")
        
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(report, forType: .string)
        
        withAnimation {
            copiedConfirmation = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation {
                copiedConfirmation = false
            }
        }
    }
}
