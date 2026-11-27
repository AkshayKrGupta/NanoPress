//
//  ContentViewModel.swift
//  NanoPress
//
//  Created by Akshay Kumar Gupta on 16/12/25.
//  Copyright © 2025 Akshay Kumar Gupta. All rights reserved.
//

import SwiftUI
import AppKit
import UniformTypeIdentifiers
import Combine

@MainActor
class ContentViewModel: ObservableObject {
    @Published var compressor = CompressionManager()
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        compressor.objectWillChange
            .sink { [weak self] _ in
                guard let self = self else { return }
                for result in self.compressor.completedResults {
                    if let err = result.error {
                        self.logSkipped(filename: result.originalURL.lastPathComponent, path: result.originalURL.path, reason: err)
                    } else if result.newSize >= result.originalSize && result.originalSize > 0 {
                        self.logSkipped(filename: result.originalURL.lastPathComponent, path: result.originalURL.path, reason: "Already optimized (compressed size >= original)")
                    }
                }
                self.objectWillChange.send()
            }
            .store(in: &cancellables)
    }
    
    @Published var pendingFiles: [URL] = []
    @Published var selectedFiles: Set<URL> = []
    @Published var lastSelectedFile: URL? = nil
    @Published var selectedSidebarItem: SidebarItem? = .general
    @Published var selectedTheme: AppTheme = .system
    
    // UI State for Drag
    @Published var isDraggingOver = false
    
    // In-App User Guide Sheet & Skipped Files Inspector
    @Published var showUserGuide = false
    @Published var showSkippedFilesSheet = false
    
    // Safety Net: Safe backup to Trash before overwrite
    @Published var safeBackupToTrash = true
    
    // Skipped & Diagnostic Items
    public struct SkippedItem: Identifiable, Hashable {
        public let id = UUID()
        public let filename: String
        public let path: String
        public let reason: String
        public let timestamp: Date = Date()
        
        public init(filename: String, path: String, reason: String) {
            self.filename = filename
            self.path = path
            self.reason = reason
        }
    }
    @Published var skippedItems: [SkippedItem] = []
    
    // Metrics & Reclaimed Storage Statistics
    var totalSpaceSaved: Int64 {
        compressor.completedResults.reduce(0) { total, item in
            guard item.error == nil else { return total }
            let saved = item.originalSize - item.newSize
            return total + max(0, saved)
        }
    }
    
    var totalOriginalSize: Int64 {
        compressor.completedResults.reduce(0) { total, item in
            guard item.error == nil else { return total }
            return total + item.originalSize
        }
    }
    
    var overallSavingPercentage: Int {
        guard totalOriginalSize > 0 else { return 0 }
        let saving = Double(totalSpaceSaved) / Double(totalOriginalSize) * 100
        return Int(max(0, saving))
    }
    
    // Notification & Toast State
    @Published var showNotification = false
    @Published var notificationMessage = ""
    @Published var isErrorNotification = false
    
    // Undo Support
    private var lastRemovedFiles: [URL] = []
    
    // MARK: - Logic Helpers
    
    func selectFiles() {
        let openPanel = NSOpenPanel()
        openPanel.title = "Select Files or Folders to Compress"
        openPanel.allowsMultipleSelection = true
        openPanel.canChooseDirectories = true
        openPanel.canChooseFiles = true
        openPanel.allowedContentTypes = [.image, .pdf, .folder]
        
        openPanel.begin { result in
            if result == .OK {
                DispatchQueue.main.async {
                    withAnimation(.spring()) {
                        for url in openPanel.urls {
                            self.addURL(url)
                        }
                    }
                }
            }
        }
    }
    
    func addURL(_ url: URL) {
        var isDir: ObjCBool = false
        if FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir), isDir.boolValue {
            scanDirectory(url)
        } else {
            addFile(url)
        }
    }
    
    func scanDirectory(_ dirURL: URL) {
        let keys: [URLResourceKey] = [.isRegularFileKey, .isDirectoryKey]
        guard let enumerator = FileManager.default.enumerator(
            at: dirURL,
            includingPropertiesForKeys: keys,
            options: [.skipsHiddenFiles, .skipsPackageDescendants]
        ) else { return }
        
        var foundCount = 0
        let allowedExtensions = ["jpg", "jpeg", "png", "heic", "tif", "tiff", "pdf"]
        for case let fileURL as URL in enumerator {
            let ext = fileURL.pathExtension.lowercased()
            if allowedExtensions.contains(ext) {
                if !pendingFiles.contains(fileURL) {
                    pendingFiles.append(fileURL)
                    foundCount += 1
                }
            }
        }
        if foundCount > 0 {
            showSuccess(message: "Added \(foundCount) files from \(dirURL.lastPathComponent)")
        } else {
            let reason = "No compatible images or PDFs found in folder: \(dirURL.lastPathComponent)"
            logSkipped(filename: dirURL.lastPathComponent, path: dirURL.path, reason: reason)
            showError(message: reason)
        }
    }
    
    func addFile(_ url: URL) {
        // 1. Validation
        let allowedExtensions = ["jpg", "jpeg", "png", "heic", "tif", "tiff", "pdf"]
        let ext = url.pathExtension.lowercased()
        guard allowedExtensions.contains(ext) else {
            let reason = "Unsupported file extension: .\(ext)"
            logSkipped(filename: url.lastPathComponent, path: url.path, reason: reason)
            showError(message: reason)
            return
        }
        
        // 2. Deduplication
        guard !pendingFiles.contains(url) else {
            let reason = "Already in active queue"
            logSkipped(filename: url.lastPathComponent, path: url.path, reason: reason)
            showError(message: "Already added: \(url.lastPathComponent)")
            return
        }
        
        // 3. Add
        pendingFiles.append(url)
    }
    
    func logSkipped(filename: String, path: String, reason: String) {
        if !skippedItems.contains(where: { $0.path == path && $0.reason == reason }) {
            skippedItems.append(SkippedItem(filename: filename, path: path, reason: reason))
        }
    }

    func showError(message: String) {
        notificationMessage = message
        isErrorNotification = true
        withAnimation {
            showNotification = true
        }
        // Auto dismiss
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            withAnimation {
                self.showNotification = false
                self.isErrorNotification = false
            }
        }
    }
    
    func showSuccess(message: String) {
        notificationMessage = message
        isErrorNotification = false
        withAnimation {
            showNotification = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
            withAnimation {
                self.showNotification = false
            }
        }
    }
    
    func handleDrop(providers: [NSItemProvider]) {
        for provider in providers {
            if provider.canLoadObject(ofClass: URL.self) {
                _ = provider.loadObject(ofClass: URL.self) { url, error in
                    if let url = url {
                        DispatchQueue.main.async {
                            withAnimation(.spring()) {
                                self.addURL(url)
                            }
                        }
                    }
                }
            }
        }
    }
    
    func startCompression() {
        guard !compressor.isProcessing, !pendingFiles.isEmpty else { return }
        withAnimation {
            compressor.compressFiles(pendingFiles)
        }
    }
    
    func chooseCustomOutputFolder() {
        let openPanel = NSOpenPanel()
        openPanel.title = "Select Output Destination Folder"
        openPanel.allowsMultipleSelection = false
        openPanel.canChooseDirectories = true
        openPanel.canChooseFiles = false
        openPanel.canCreateDirectories = true
        
        openPanel.begin { result in
            if result == .OK, let url = openPanel.url {
                DispatchQueue.main.async {
                    withAnimation {
                        self.compressor.customOutputFolderURL = url
                        self.showSuccess(message: "Output folder set to: \(url.lastPathComponent)")
                    }
                }
            }
        }
    }
    
    func themeIcon(for theme: AppTheme) -> String {
        switch theme {
        case .light: return "sun.max.fill"
        case .dark: return "moon.fill"
        case .system: return "gearshape.fill"
        }
    }
    
    // MARK: - Keyboard & Selection Actions
    
    func selectAllFiles() {
        withAnimation {
            selectedFiles = Set(pendingFiles)
            if lastSelectedFile == nil {
                lastSelectedFile = pendingFiles.first
            }
        }
    }
    
    func newBatch() {
        withAnimation {
            pendingFiles.removeAll()
            selectedFiles.removeAll()
            compressor.completedResults.removeAll()
            lastSelectedFile = nil
            showSuccess(message: "Started new compression session")
        }
    }
    
    func previewSelectedFile() {
        if let target = lastSelectedFile ?? selectedFiles.first ?? pendingFiles.first {
            if let completed = compressor.completedResults.first(where: { $0.originalURL == target || $0.destinationURL == target }) {
                QuickLookComparisonManager.shared.showComparison(original: completed.originalURL, compressed: completed.destinationURL)
            } else {
                QuickLookComparisonManager.shared.showPreview(url: target)
            }
        } else if let firstCompleted = compressor.completedResults.first {
            QuickLookComparisonManager.shared.showComparison(original: firstCompleted.originalURL, compressed: firstCompleted.destinationURL)
        }
    }

    func handleKeyCommand(_ key: String, modifiers: NSEvent.ModifierFlags) {
        if modifiers.contains(.command) {
            switch key.lowercased() {
            case "n":
                newBatch()
            case "a":
                selectAllFiles()
            case "o":
                selectFiles()
            case "r":
                if !compressor.isProcessing && !pendingFiles.isEmpty {
                    startCompression()
                }
            case "?", "/":
                showUserGuide = true
            case "z":
                undoRemoval()
            default:
                break
            }
        } else if key == " " {
            previewSelectedFile()
        } else if key == "\r" {
            if !compressor.isProcessing && !pendingFiles.isEmpty {
                startCompression()
            }
        } else if key == String(UnicodeScalar(NSDeleteCharacter)!) || key == String(UnicodeScalar(NSBackspaceCharacter)!) {
            removeSelectedFiles()
        } else if key == String(UnicodeScalar(27)!) { // Escape
            clearCompleted()
        }
    }
    
    func toggleFileSelection(_ url: URL, modifiers: NSEvent.ModifierFlags) {
        if modifiers.contains(.command) {
            // Command+Click: Toggle individual selection
            if selectedFiles.contains(url) {
                selectedFiles.remove(url)
            } else {
                selectedFiles.insert(url)
                lastSelectedFile = url
            }
        } else if modifiers.contains(.shift), let lastSelected = lastSelectedFile,
                  let startIndex = pendingFiles.firstIndex(of: lastSelected),
                  let endIndex = pendingFiles.firstIndex(of: url) {
            // Shift+Click: Select range
            let range = min(startIndex, endIndex)...max(startIndex, endIndex)
            for i in range {
                selectedFiles.insert(pendingFiles[i])
            }
            lastSelectedFile = url
        } else {
            // Regular click: Select only this file
            selectedFiles = [url]
            lastSelectedFile = url
        }
    }
    
    func removeFile(_ url: URL) {
        if let index = pendingFiles.firstIndex(of: url) {
            lastRemovedFiles = [url]
            pendingFiles.remove(at: index)
            selectedFiles.remove(url)
            showSuccess(message: "Removed \(url.lastPathComponent)")
        }
    }
    
    func removeSelectedFiles() {
        guard !selectedFiles.isEmpty else { return }
        withAnimation {
            lastRemovedFiles = Array(selectedFiles)
            pendingFiles.removeAll { selectedFiles.contains($0) }
            selectedFiles.removeAll()
            showSuccess(message: "Removed \(lastRemovedFiles.count) file(s)")
        }
    }
    
    func undoRemoval() {
        guard !lastRemovedFiles.isEmpty else { return }
        withAnimation {
            for url in lastRemovedFiles {
                if !pendingFiles.contains(url) {
                    pendingFiles.append(url)
                }
            }
            lastRemovedFiles.removeAll()
            showSuccess(message: "Restored files to queue")
        }
    }
    
    func clearCompleted() {
        withAnimation {
            if !compressor.completedResults.isEmpty {
                compressor.completedResults.removeAll()
                pendingFiles.removeAll()
                selectedFiles.removeAll()
            }
        }
    }
}
