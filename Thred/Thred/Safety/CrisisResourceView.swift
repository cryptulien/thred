import SwiftUI
import ThredDesign

/// Shown to the user after their journal entry trips the on-device safety
/// pre-filter. Intentionally spare and direct. No gamification, no dismissal
/// trickery — two tap targets are real phone numbers and one opens a compose
/// sheet pointed at the user's clinician contact.
struct CrisisResourceView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Tokens.Spacing.lg) {
                VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
                    Text("YOU ARE NOT ALONE").thredCaptionChrome()
                    Text("Some of what you wrote reads as a call for support.")
                        .font(.thredTitle())
                        .foregroundStyle(Color.thredPrimaryText)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("If you are in immediate danger, or if you want to talk to someone tonight, reach one of the services below.")
                        .font(.thredBody())
                        .foregroundStyle(Color.thredMute)
                        .fixedSize(horizontal: false, vertical: true)
                }

                VStack(spacing: Tokens.Spacing.md) {
                    resourceRow(
                        region: "UNITED STATES",
                        service: "988 Suicide & Crisis Lifeline",
                        subtitle: "Call or text · 24 / 7 · English, Spanish",
                        tel: "988"
                    )
                    resourceRow(
                        region: "FRANCE",
                        service: "3114 · Numéro national de prévention du suicide",
                        subtitle: "Appel gratuit · 24 / 7 · anonyme",
                        tel: "3114"
                    )
                    resourceRow(
                        region: "UNITED KINGDOM",
                        service: "Samaritans · 116 123",
                        subtitle: "Call any time, any reason",
                        tel: "116123"
                    )
                    resourceRow(
                        region: "INTERNATIONAL",
                        service: "findahelpline.com",
                        subtitle: "Crisis lines in 130+ countries",
                        url: "https://findahelpline.com"
                    )
                }

                VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
                    Text("CONTACT YOUR CLINICIAN").thredCaptionChrome()
                    Text("If you are already in care, your clinician is the person who knows your situation. Consider messaging them today.")
                        .font(.thredBody())
                        .foregroundStyle(Color.thredPrimaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Button {
                    dismiss()
                } label: {
                    Text("Close")
                        .font(.thredBody())
                        .frame(maxWidth: .infinity, minHeight: Tokens.Layout.minHitTarget)
                }
                .buttonStyle(.bordered)
                .tint(.thredInk)
            }
            .padding(Tokens.Spacing.lg)
        }
        .background(Color.thredBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: — Row

    private func resourceRow(region: String, service: String, subtitle: String, tel: String? = nil, url: String? = nil) -> some View {
        Group {
            if let tel, let phoneURL = URL(string: "tel://\(tel)") {
                Link(destination: phoneURL) { rowContent(region: region, service: service, subtitle: subtitle) }
            } else if let url, let web = URL(string: url) {
                Link(destination: web) { rowContent(region: region, service: service, subtitle: subtitle) }
            } else {
                rowContent(region: region, service: service, subtitle: subtitle)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(region) — \(service)")
        .accessibilityHint(tel != nil ? "Double tap to call \(tel!)" : (url != nil ? "Double tap to open website" : ""))
        .accessibilityAddTraits(.isButton)
    }

    private func rowContent(region: String, service: String, subtitle: String) -> some View {
        HStack(alignment: .top, spacing: Tokens.Spacing.md) {
            Rectangle()
                .fill(Color.thredCoral)
                .frame(width: 3)
            VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
                Text(region).thredCaptionChrome()
                Text(service)
                    .font(.thredBody())
                    .foregroundStyle(Color.thredPrimaryText)
                    .fixedSize(horizontal: false, vertical: true)
                Text(subtitle)
                    .font(.thredCaption())
                    .foregroundStyle(Color.thredMute)
            }
            Spacer()
        }
        .padding(.vertical, Tokens.Spacing.md)
        .padding(.horizontal, Tokens.Spacing.md)
        .background(Color.thredCoral.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.card))
    }
}

#Preview {
    CrisisResourceView()
}
