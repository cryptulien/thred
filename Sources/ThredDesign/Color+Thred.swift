import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

public extension Color {

    /// Hex parser — accepts `#RRGGBB` and `#RRGGBBAA`. Invalid strings return `.clear`.
    init(thredHex: String) {
        var raw = thredHex
        if raw.hasPrefix("#") { raw.removeFirst() }
        var rgba: UInt64 = 0
        Scanner(string: raw).scanHexInt64(&rgba)
        let r, g, b, a: Double
        switch raw.count {
        case 6:
            r = Double((rgba & 0xFF0000) >> 16) / 255
            g = Double((rgba & 0x00FF00) >> 8) / 255
            b = Double(rgba & 0x0000FF) / 255
            a = 1.0
        case 8:
            r = Double((rgba & 0xFF000000) >> 24) / 255
            g = Double((rgba & 0x00FF0000) >> 16) / 255
            b = Double((rgba & 0x0000FF00) >> 8) / 255
            a = Double(rgba & 0x000000FF) / 255
        default:
            r = 0; g = 0; b = 0; a = 0
        }
        self.init(.sRGB, red: r, green: g, blue: b, opacity: a)
    }

    /// Static palette. Canonical hex values live in `Tokens.Hex`.
    static let thredInk      = Color(thredHex: Tokens.Hex.ink)
    static let thredIndigo   = Color(thredHex: Tokens.Hex.indigo)
    static let thredCoral    = Color(thredHex: Tokens.Hex.coral)
    static let thredPaper    = Color(thredHex: Tokens.Hex.paper)
    static let thredPaper2   = Color(thredHex: Tokens.Hex.paper2)

    /// Hairline dividers. 14% alpha over ink.
    static let thredRule     = Color(thredHex: Tokens.Hex.ruleInk).opacity(0.14)
    /// Secondary text. 58% alpha over ink.
    static let thredMute     = Color(thredHex: Tokens.Hex.muteInk).opacity(0.58)

    // MARK: — Semantic tokens that adapt to colour scheme
    //
    // On iOS we produce a dynamic `UIColor` that resolves at render time against the
    // current `UITraitCollection`. On macOS we return the light-mode value because the
    // product target is iPhone-only; macOS consumers exist only in tests.

    /// Primary text — ink in light mode, paper in dark.
    static var thredPrimaryText: Color {
        #if canImport(UIKit)
        Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(red: 244/255, green: 241/255, blue: 234/255, alpha: 1)
                : UIColor(red: 14/255, green: 16/255, blue: 32/255, alpha: 1)
        })
        #else
        return .thredInk
        #endif
    }

    /// Background — paper in light mode, near-black ink in dark.
    static var thredBackground: Color {
        #if canImport(UIKit)
        Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(red: 14/255, green: 16/255, blue: 32/255, alpha: 1)
                : UIColor(red: 244/255, green: 241/255, blue: 234/255, alpha: 1)
        })
        #else
        return .thredPaper
        #endif
    }

    /// Elevated surface — paper-2 in light mode, subtly raised ink in dark.
    /// Dark value chosen to read as "raised over background" without
    /// drifting toward saturated indigo (kept ~18% luminance delta).
    static var thredSurface: Color {
        #if canImport(UIKit)
        Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(red: 22/255, green: 24/255, blue: 40/255, alpha: 1)
                : UIColor(red: 234/255, green: 230/255, blue: 220/255, alpha: 1)
        })
        #else
        return .thredPaper2
        #endif
    }
}
