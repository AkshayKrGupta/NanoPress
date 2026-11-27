//
//  NanoPressTests.swift
//  NanoPressTests
//
//  Created by Akshay Kumar Gupta on 19/09/26.
//  Copyright © 2026 Akshay Kumar Gupta. All rights reserved.
//

import XCTest
@testable import NanoPress

final class NanoPressTests: XCTestCase {
    
    func testCompressionResultSavings() {
        let originalURL = URL(fileURLWithPath: "/tmp/sample.png")
        let destURL = URL(fileURLWithPath: "/tmp/sample_compressed.png")
        let originalSize: Int64 = 1_000_000
        let newSize: Int64 = 400_000
        
        let result = CompressionResult(
            originalURL: originalURL,
            destinationURL: destURL,
            originalSize: originalSize,
            newSize: newSize
        )
        
        XCTAssertEqual(result.originalSize, originalSize)
        XCTAssertEqual(result.newSize, newSize)
        XCTAssertNil(result.error)
        
        let savingsBytes = result.originalSize - result.newSize
        let savingsPercent = Double(savingsBytes) / Double(result.originalSize) * 100
        XCTAssertEqual(savingsBytes, 600_000)
        XCTAssertEqual(Int(savingsPercent), 60)
    }
    
    func testPDFCompressionModes() {
        let standard = PDFCompressionMode.standard
        let aggressive = PDFCompressionMode.aggressive
        
        XCTAssertEqual(standard.rawValue, "Standard")
        XCTAssertEqual(aggressive.rawValue, "Aggressive")
        XCTAssertFalse(standard.description.isEmpty)
        XCTAssertFalse(aggressive.description.isEmpty)
    }
    
    func testAppThemes() {
        let themes = AppTheme.allCases
        XCTAssertEqual(themes.count, 3)
        XCTAssertTrue(themes.contains(.system))
        XCTAssertTrue(themes.contains(.light))
        XCTAssertTrue(themes.contains(.dark))
    }
    
    func testAppErrorDescriptions() {
        let unsupported = AppError.unsupportedFormat("xyz")
        XCTAssertTrue(unsupported.localizedDescription.contains("xyz"))
        
        let invalid = AppError.invalidInput("test.pdf")
        XCTAssertTrue(invalid.localizedDescription.contains("test.pdf"))
    }
    
    @MainActor
    func testOutputLocationModesAndDestinationURLs() {
        let modes = OutputLocationMode.allCases
        XCTAssertEqual(modes.count, 3)
        
        let manager = CompressionManager()
        let sampleURL = URL(fileURLWithPath: "/Users/test/Documents/photo.jpg")
        
        // Mode 1: Same folder with suffix
        manager.outputMode = .sameFolderWithSuffix
        let dest1 = manager.determineDestinationURL(for: sampleURL)
        XCTAssertEqual(dest1.lastPathComponent, "photo_compressed.jpg")
        XCTAssertEqual(dest1.deletingLastPathComponent().path, "/Users/test/Documents")
        
        // Mode 2: Overwrite original
        manager.outputMode = .overwriteOriginal
        let dest2 = manager.determineDestinationURL(for: sampleURL)
        XCTAssertEqual(dest2.path, sampleURL.path)
        
        // Mode 3: Custom folder
        manager.outputMode = .customFolder
        let customDir = URL(fileURLWithPath: "/Users/test/Export")
        manager.customOutputFolderURL = customDir
        let dest3 = manager.determineDestinationURL(for: sampleURL)
        XCTAssertEqual(dest3.path, "/Users/test/Export/photo.jpg")
    }
}
