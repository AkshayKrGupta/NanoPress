//
//  AppIconLoader.swift
//  NanoPress
//
//  Created by Akshay Kumar Gupta on 19/09/26.
//  Copyright © 2026 Akshay Kumar Gupta. All rights reserved.
//

import SwiftUI
import AppKit

public struct AppIconLoader: View {
    var size: CGFloat = 80
    
    public init(size: CGFloat = 80) {
        self.size = size
    }
    
    public var body: some View {
        Group {
            if let image = loadAppIcon() {
                Image(nsImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: size, height: size)
            } else {
                // Fallback icon with dynamic gradient styling
                ZStack {
                    RoundedRectangle(cornerRadius: size * 0.22)
                        .fill(FrostTheme.accentGradient)
                        .frame(width: size, height: size)
                        .shadow(color: FrostTheme.Colors.brand.opacity(0.35), radius: 8, y: 4)
                    
                    Image(systemName: "bolt.fill")
                        .font(.system(size: size * 0.5, weight: .bold))
                        .foregroundStyle(.white)
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: size * 0.22))
        .shadow(color: .black.opacity(0.15), radius: 6, y: 3)
    }
    
    private func loadAppIcon() -> NSImage? {
        // 1. Try Bundle resource
        if let bundlePath = Bundle.main.path(forResource: "AppIcon", ofType: "png"),
           let img = NSImage(contentsOfFile: bundlePath) {
            return img
        }
        
        // 2. Try Module bundle if present
        #if SWIFT_PACKAGE
        if let modulePath = Bundle.module.path(forResource: "AppIcon", ofType: "png"),
           let img = NSImage(contentsOfFile: modulePath) {
            return img
        }
        #endif
        
        // 3. Try Relative path from executable/current working dir
        let localPaths = [
            "AppIcon.png",
            "Sources/NanoPress/Resources/AppIcon.png",
            "../Resources/AppIcon.png"
        ]
        
        for path in localPaths {
            if FileManager.default.fileExists(atPath: path),
               let img = NSImage(contentsOfFile: path) {
                return img
            }
        }
        
        // 4. Try NSApplication icon
        if let appIcon = NSApplication.shared.applicationIconImage, appIcon.isValid {
            return appIcon
        }
        
        return nil
    }
}
