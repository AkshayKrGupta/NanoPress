//
//  DesignSystem.swift
//  NanoPress
//
//  Created by Akshay Kumar Gupta on 19/12/25.
//  Copyright © 2025 Akshay Kumar Gupta. All rights reserved.
//

import SwiftUI
import AppKit

// MARK: - Frost Theme & Brand Language

@MainActor
public struct FrostTheme {
    
    // MARK: - Background Canvas Gradients
    
    /// Background gradient for light mode
    public static let backgroundGradient = LinearGradient(
        colors: [
            Color(red: 0.91, green: 0.92, blue: 0.96),   // #E8EAF6 (soft periwinkle)
            Color(red: 0.96, green: 0.97, blue: 0.98)    // #F5F7FA (ice mist)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    /// Background gradient for dark mode
    public static let darkBackgroundGradient = LinearGradient(
        colors: [
            Color(red: 0.08, green: 0.09, blue: 0.14),   // #141724 (deep obsidian navy)
            Color(red: 0.11, green: 0.12, blue: 0.18)    // #1C1F2E (midnight slate)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // MARK: - Accent Gradients
    
    private static let fallbackAccentGradient = LinearGradient(
        colors: [
            Color(red: 0.39, green: 0.40, blue: 0.95),   // #6366F1 (Indigo)
            Color(red: 0.66, green: 0.33, blue: 0.97)    // #A855F7 (Purple)
        ],
        startPoint: .leading,
        endPoint: .trailing
    )
    
    /// Dynamic HSB stops calculated from the macOS System Accent Color
    private static var accentStops: (Color, Color)? {
        guard let rgb = NSColor.controlAccentColor.usingColorSpace(.deviceRGB) else { return nil }
        var h: CGFloat = 0, s: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        rgb.getHue(&h, saturation: &s, brightness: &b, alpha: &a)
        let s1 = max(s, 0.35)
        let b1 = max(b, 0.70)
        let primary = Color(hue: Double(h), saturation: Double(s1), brightness: Double(b1))
        let h2 = (h + (28.0 / 360.0)).truncatingRemainder(dividingBy: 1.0)
        let s2 = max(s1 - 0.08, 0.30)
        let b2 = min(b1 + 0.04, 1.0)
        let alt = Color(hue: Double(h2), saturation: Double(s2), brightness: Double(b2))
        return (primary, alt)
    }
    
    /// Dynamic accent gradient adapting to system accent
    public static var accentGradient: LinearGradient {
        if let stops = accentStops {
            return LinearGradient(
                colors: [stops.0, stops.1],
                startPoint: .leading,
                endPoint: .trailing
            )
        }
        return fallbackAccentGradient
    }
    
    /// Vertical accent gradient variant
    public static var accentGradientVertical: LinearGradient {
        if let stops = accentStops {
            return LinearGradient(
                colors: [stops.0, stops.1],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        return LinearGradient(
            colors: [
                Color(red: 0.39, green: 0.40, blue: 0.95),
                Color(red: 0.66, green: 0.33, blue: 0.97)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }
    
    // MARK: - Semantic Colors
    
    @MainActor
    public struct Colors {
        public static var brand: Color {
            FrostTheme.accentStops?.0 ?? Color(red: 0.39, green: 0.40, blue: 0.95)
        }
        
        public static var brandAlt: Color {
            FrostTheme.accentStops?.1 ?? Color(red: 0.66, green: 0.33, blue: 0.97)
        }
        
        public static let success = Color(red: 0.20, green: 0.78, blue: 0.35)     // #34C759
        public static let warning = Color(red: 1.00, green: 0.58, blue: 0.00)     // #FF9500
        public static let destructive = Color(red: 1.00, green: 0.23, blue: 0.19) // #FF3B30
    }
    
    // MARK: - Spacing Tokens
    
    public struct Spacing {
        public static let xs: CGFloat = 4
        public static let sm: CGFloat = 8
        public static let md: CGFloat = 12
        public static let lg: CGFloat = 16
        public static let xl: CGFloat = 24
        public static let xxl: CGFloat = 32
    }
    
    // MARK: - Corner Radius Tokens
    
    public struct CornerRadius {
        public static let small: CGFloat = 8
        public static let medium: CGFloat = 12
        public static let large: CGFloat = 16
        public static let card: CGFloat = 20
    }
}

// MARK: - Typography Hierarchy

extension Font {
    /// Hero App Title (36pt bold rounded)
    public static var heroTitle: Font {
        .system(size: 34, weight: .bold, design: .rounded)
    }
    
    /// View Header (22pt semibold rounded)
    public static var viewHeader: Font {
        .system(size: 22, weight: .semibold, design: .rounded)
    }
    
    /// Section Title (15pt semibold rounded)
    public static var sectionTitle: Font {
        .system(size: 15, weight: .semibold, design: .rounded)
    }
    
    /// Body Medium (13pt medium rounded)
    public static var bodyMedium: Font {
        .system(size: 13, weight: .medium, design: .rounded)
    }
    
    /// Secondary Copy / Subheadline (12pt regular rounded)
    public static var secondarySubhead: Font {
        .system(size: 12, weight: .regular, design: .rounded)
    }
    
    /// Micro Caption / Tag (10-11pt medium)
    public static var tagCaption: Font {
        .system(size: 10, weight: .medium, design: .rounded)
    }
}

// MARK: - Frost Card Modifier

public struct FrostCardModifier: ViewModifier {
    @Environment(\.colorScheme) var colorScheme
    var isSelected: Bool = false
    var cornerRadius: CGFloat = FrostTheme.CornerRadius.card
    var padding: CGFloat = FrostTheme.Spacing.lg
    
    public func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(.ultraThinMaterial)
            .cornerRadius(cornerRadius)
            .shadow(
                color: colorScheme == .dark ? .black.opacity(0.35) : .black.opacity(0.06),
                radius: 12,
                x: 0,
                y: 4
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .strokeBorder(
                        isSelected ?
                            AnyShapeStyle(FrostTheme.accentGradient) :
                            AnyShapeStyle(colorScheme == .dark ? Color.white.opacity(0.12) : Color.white.opacity(0.40)),
                        lineWidth: isSelected ? 2 : 1
                    )
            )
    }
}

// MARK: - Frost Button Modifier

public struct FrostButtonModifier: ViewModifier {
    @Environment(\.colorScheme) var colorScheme
    var isProminent: Bool = false
    
    public func body(content: Content) -> some View {
        content
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                Group {
                    if isProminent {
                        FrostTheme.accentGradient
                    } else {
                        LinearGradient(
                            colors: [
                                colorScheme == .dark ? Color.white.opacity(0.10) : Color.white.opacity(0.60),
                                colorScheme == .dark ? Color.white.opacity(0.05) : Color.white.opacity(0.30)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    }
                }
            )
            .foregroundStyle(isProminent ? Color.white : Color.primary)
            .cornerRadius(FrostTheme.CornerRadius.small)
            .overlay(
                RoundedRectangle(cornerRadius: FrostTheme.CornerRadius.small)
                    .strokeBorder(
                        isProminent ?
                            Color.white.opacity(0.25) :
                            (colorScheme == .dark ? Color.white.opacity(0.15) : Color.black.opacity(0.08)),
                        lineWidth: 1
                    )
            )
            .shadow(
                color: isProminent ? FrostTheme.Colors.brand.opacity(0.35) : .clear,
                radius: 6,
                y: 2
            )
    }
}

// MARK: - View Extensions

extension View {
    /// Apply Frost Card liquid glass styling
    public func frostCard(isSelected: Bool = false, cornerRadius: CGFloat = FrostTheme.CornerRadius.card, padding: CGFloat = FrostTheme.Spacing.lg) -> some View {
        modifier(FrostCardModifier(isSelected: isSelected, cornerRadius: cornerRadius, padding: padding))
    }
    
    /// Apply Frost interactive button styling
    public func frostButton(isProminent: Bool = false) -> some View {
        modifier(FrostButtonModifier(isProminent: isProminent))
    }
    
    /// Gradient Text
    public func gradientForeground() -> some View {
        self.overlay(
            FrostTheme.accentGradient
                .mask(self)
        )
    }
    
    /// Ambient glow modifier
    @MainActor
    public func glow(color: Color? = nil, radius: CGFloat = 16, opacity: Double = 0.3) -> some View {
        let resolved = color ?? FrostTheme.Colors.brand
        return self.shadow(color: resolved.opacity(opacity), radius: radius, x: 0, y: 0)
    }
}
