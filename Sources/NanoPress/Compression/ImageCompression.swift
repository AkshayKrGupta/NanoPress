//
//  ImageCompression.swift
//  NanoPress
//
//  Created by Akshay Kumar Gupta on 16/12/25.
//  Copyright © 2025 Akshay Kumar Gupta. All rights reserved.
//

import Foundation
import ImageIO
import UniformTypeIdentifiers

/// Extension for handling image compression
extension CompressionManager {
    
    func compressImageType(at url: URL, to destURL: URL) async -> Result<URL, AppError> {
        let safeBackup = await MainActor.run { self.safeBackupToTrash }
        return await Task.detached(priority: .userInitiated) { [compressionQuality, safeBackup] () -> Result<URL, AppError> in
            guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else {
                return .failure(.invalidInput(url.lastPathComponent))
            }
            
            let ext = url.pathExtension
            let tempDir = FileManager.default.temporaryDirectory
            let tempDestURL = tempDir.appendingPathComponent(UUID().uuidString + "." + ext)
            
            // Get original file size
            let originalSize = (try? FileManager.default.attributesOfItem(atPath: url.path)[.size] as? Int64) ?? 0
            
            // Identify correct type
            guard let utType = UTType(filenameExtension: ext),
                  let destination = CGImageDestinationCreateWithURL(tempDestURL as CFURL, utType.identifier as CFString, 1, nil) else {
                return .failure(.conversionFailed)
            }
            
            let options: [String: Any] = [
                kCGImageDestinationLossyCompressionQuality as String: compressionQuality,
                kCGImageDestinationOptimizeColorForSharing as String: true
            ]
            
            CGImageDestinationAddImageFromSource(destination, source, 0, options as CFDictionary)
            
            guard CGImageDestinationFinalize(destination) else {
                try? FileManager.default.removeItem(at: tempDestURL)
                return .failure(.saveFailed)
            }
            
            // Check if compressed file is actually smaller
            let compressedSize = (try? FileManager.default.attributesOfItem(atPath: tempDestURL.path)[.size] as? Int64) ?? 0
            
            if compressedSize >= originalSize {
                // Compressed version is larger or same size - copy original instead
                try? FileManager.default.removeItem(at: tempDestURL)
                try? FileManager.default.copyItem(at: url, to: tempDestURL)
            }
            
            // Safety Net: If destination already exists, safely move it to System Trash
            if FileManager.default.fileExists(atPath: destURL.path) {
                if safeBackup {
                    try? FileManager.default.trashItem(at: destURL, resultingItemURL: nil)
                } else {
                    try? FileManager.default.removeItem(at: destURL)
                }
            }
            
            do {
                try FileManager.default.moveItem(at: tempDestURL, to: destURL)
                return .success(destURL)
            } catch {
                try? FileManager.default.removeItem(at: tempDestURL)
                return .failure(.saveFailed)
            }
        }.value
    }
}
