import SwiftUI

public extension Font {

    static func thredDisplay() -> Font {
        .system(size: Tokens.TypeSize.display, weight: .regular, design: .default)
    }

    static func thredTitle() -> Font {
        .system(size: Tokens.TypeSize.title, weight: .medium, design: .default)
    }

    static func thredBody() -> Font {
        .system(size: Tokens.TypeSize.body, weight: .regular, design: .default)
    }

    static func thredBodyLarge() -> Font {
        .system(size: Tokens.TypeSize.bodyLarge, weight: .regular, design: .default)
    }

    static func thredCaption() -> Font {
        .system(size: Tokens.TypeSize.caption, weight: .regular, design: .default)
    }

    /// SF Mono for numeric chrome labels (timestamps, scores, dev tools).
    static func thredMono(_ size: CGFloat = Tokens.TypeSize.mono) -> Font {
        .system(size: size, weight: .regular, design: .monospaced)
    }

    /// iOS ships "New York" as the system serif — it's the closest stock-
    /// available analogue to Fraunces (transitional serif, high contrast,
    /// modest tracking). Used for every H1/H2 and for numeric readouts in
    /// the check-in / trends / network views.
    static func thredSerif(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }

    /// Convenience display size matching the mockup (screen 01, screen 03).
    static func thredSerifDisplay() -> Font {
        .system(size: 40, weight: .regular, design: .serif)
    }

    /// Convenience title size matching the mockup (screen 02, 04, 05).
    static func thredSerifTitle() -> Font {
        .system(size: 30, weight: .regular, design: .serif)
    }

    /// Body prose in the journal cards and interpretation card — serif read.
    static func thredSerifBody() -> Font {
        .system(size: 16, weight: .regular, design: .serif)
    }
}

public extension Text {
    /// Uppercase mono caption chrome — used for section labels, timestamps, etc.
    /// Design-system §3 calls this "caption/mono" with tracking 0.08–0.14.
    func thredCaptionChrome() -> some View {
        self
            .font(.thredMono())
            .tracking(Tokens.Tracking.caption)
            .textCase(.uppercase)
            .foregroundStyle(Color.thredMute)
    }
}
