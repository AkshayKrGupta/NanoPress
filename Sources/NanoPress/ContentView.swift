//
//  ContentView.swift
//  NanoPress
//
//  Created by Akshay Kumar Gupta on 16/12/25.
//  Copyright © 2025 Akshay Kumar Gupta. All rights reserved.
//

import SwiftUI
import AppKit

struct ContentView: View {
    @StateObject private var viewModel = ContentViewModel()
    
    var body: some View {
        NavigationSplitView {
            // Sidebar
            SidebarView(viewModel: viewModel)
                .navigationTitle("NanoPress")
                .navigationSplitViewColumnWidth(min: 220, ideal: 250, max: 300)
        } detail: {
            // Main Content Area
            MainContentView(viewModel: viewModel)
        }
        .frame(minWidth: 720, minHeight: 480)
        .preferredColorScheme(viewModel.selectedTheme == .system ? nil : (viewModel.selectedTheme == .dark ? .dark : .light))
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("NewBatch"))) { _ in
            viewModel.newBatch()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("BrowseFiles"))) { _ in
            viewModel.selectFiles()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("StartCompression"))) { _ in
            viewModel.startCompression()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("QuickLookPreview"))) { _ in
            viewModel.previewSelectedFile()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("SelectAllFiles"))) { _ in
            viewModel.selectAllFiles()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("RemoveSelected"))) { _ in
            viewModel.removeSelectedFiles()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("OpenUserGuide"))) { _ in
            viewModel.showUserGuide = true
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("OpenFilesFromExternal"))) { notification in
            if let url = notification.object as? URL {
                viewModel.addURL(url)
            }
        }
        .onOpenURL { url in
            viewModel.addURL(url)
        }
    }
}
