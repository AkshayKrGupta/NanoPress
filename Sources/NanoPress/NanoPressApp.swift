//
//  NanoPressApp.swift
//  NanoPress
//
//  Created by Akshay Kumar Gupta on 16/12/25.
//  Copyright © 2025 Akshay Kumar Gupta. All rights reserved.
//

import SwiftUI

@main
struct NanoPressApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .windowStyle(HiddenTitleBarWindowStyle())
        .commands {
            SidebarCommands()
            
            CommandGroup(after: .newItem) {
                Button("New Batch") {
                    NotificationCenter.default.post(name: NSNotification.Name("NewBatch"), object: nil)
                }
                .keyboardShortcut("n", modifiers: .command)

                Button("Browse Files...") {
                    NotificationCenter.default.post(name: NSNotification.Name("BrowseFiles"), object: nil)
                }
                .keyboardShortcut("o", modifiers: .command)
                
                Button("Start Compression") {
                    NotificationCenter.default.post(name: NSNotification.Name("StartCompression"), object: nil)
                }
                .keyboardShortcut("r", modifiers: .command)
                
                Divider()
                
                Button("Quick Look Preview") {
                    NotificationCenter.default.post(name: NSNotification.Name("QuickLookPreview"), object: nil)
                }
                .keyboardShortcut(.space, modifiers: [])

                Button("Select All") {
                    NotificationCenter.default.post(name: NSNotification.Name("SelectAllFiles"), object: nil)
                }
                .keyboardShortcut("a", modifiers: .command)
                
                Button("Remove Selected") {
                    NotificationCenter.default.post(name: NSNotification.Name("RemoveSelected"), object: nil)
                }
                .keyboardShortcut(.delete, modifiers: [])
            }
            
            CommandGroup(replacing: .help) {
                Button("NanoPress User Guide") {
                    NotificationCenter.default.post(name: NSNotification.Name("OpenUserGuide"), object: nil)
                }
                .keyboardShortcut("?", modifiers: .command)
                
                Divider()
                
                Link("NanoPress on GitHub", destination: URL(string: "https://github.com/AkshayKrGupta/NanoPress")!)
                Link("Report an Issue...", destination: URL(string: "https://github.com/AkshayKrGupta/NanoPress/issues")!)
            }
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        if let window = NSApplication.shared.windows.first {
            window.isOpaque = false
            window.backgroundColor = .clear
            window.titlebarAppearsTransparent = true
            window.styleMask.insert(.fullSizeContentView)
        }
    }
    
    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
            NotificationCenter.default.post(name: NSNotification.Name("OpenFilesFromExternal"), object: url)
        }
    }
}
