//
//  SidebarFooterView.swift
//  NanoPress
//
//  Created by Akshay Kumar Gupta on 16/12/25.
//  Copyright © 2025 Akshay Kumar Gupta. All rights reserved.
//

import SwiftUI
import AppKit

struct SidebarFooterView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Divider()
            
            HStack {
                Link("Made with ❤️ by Akshay Kumar Gupta", destination: URL(string: "https://github.com/AkshayKrGupta")!)
                    .font(.tagCaption)
                    .foregroundStyle(.secondary)
                    .onHover { isHovering in
                        if isHovering {
                            NSCursor.pointingHand.push()
                        } else {
                            NSCursor.pop()
                        }
                    }
                Spacer()
                Text("v1.0.0")
                    .font(.tagCaption)
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, FrostTheme.Spacing.md)
            .padding(.vertical, FrostTheme.Spacing.sm)
        }
        .background(.ultraThinMaterial)
    }
}
