import SwiftUI

/// Design tokens extracted from `docs/design-system.md`. Every value is normative.
/// Do not inline hex literals anywhere else in the codebase; add a token here instead.
public enum Tokens {

    // MARK: Colour (hex strings — canonical source of truth)
    public enum Hex {
        public static let ink       = "#0E1020"
        public static let indigo    = "#2B2D7A"
        public static let coral     = "#D85A30"
        public static let paper     = "#F4F1EA"
        public static let paper2    = "#EAE6DC"
        /// Rule and mute are semantic overlays; their effective RGBA is derived in Color+Thred.
        public static let ruleInk   = "#0E1020"  // 14% alpha
        public static let muteInk   = "#0E1020"  // 58% alpha
    }

    // MARK: Typography scale (iPhone-calibrated from design-system.md §3)
    public enum TypeSize {
        public static let display: CGFloat    = 34
        public static let title: CGFloat      = 24
        public static let body: CGFloat       = 17
        public static let bodyLarge: CGFloat  = 20
        public static let caption: CGFloat    = 12
        public static let mono: CGFloat       = 11
    }

    public enum Tracking {
        public static let display: CGFloat = -0.025
        public static let title: CGFloat   = -0.02
        public static let body: CGFloat    = 0
        public static let caption: CGFloat = 0.08
    }

    // MARK: Spacing & radius
    public enum Spacing {
        public static let hair: CGFloat   = 2
        public static let xs: CGFloat     = 4
        public static let sm: CGFloat     = 8
        public static let md: CGFloat     = 16
        public static let lg: CGFloat     = 24
        public static let xl: CGFloat     = 40
    }

    public enum Radius {
        public static let card: CGFloat   = 2
        public static let pill: CGFloat   = 999
        public static let list: CGFloat   = 26  // iOS inset-card convention
    }

    // MARK: Network visualisation (design-system §4)
    public enum Network {
        public static let nodeRadiusMin: CGFloat    = 12
        public static let nodeRadiusMax: CGFloat    = 36
        public static let nodeStrokeWidth: CGFloat  = 2
        public static let edgeMinWidth: CGFloat     = 1.5
        public static let edgeMaxWidth: CGFloat     = 4
        public static let edgeOpacityMin: Double    = 0.45
        public static let edgeOpacityMax: Double    = 0.75
        public static let edgeDashLag1: [CGFloat]   = [6, 6]
    }

    // MARK: Hit targets & motion
    public enum Layout {
        public static let minHitTarget: CGFloat   = 44
        public static let minBodyPoint: CGFloat   = 15
    }

    public enum Motion {
        public static let defaultDuration: Double = 0.2
        public static let networkReveal: Double   = 0.6
        public static let dampingStop: Double     = 0.3
    }
}
