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
