import SwiftUI
import ThredCrypto
import ThredDesign

/// Compact Settings row that lets the user paste their Anthropic API key
/// into the Keychain-backed `APIKeyStore`. No key is ever displayed back;
/// we show only its presence and the last four characters for identification.
struct APIKeyRow: View {
    @State private var entered: String = ""
    @State private var status: String = ""
    @State private var storedKeyTail: String? = nil
    @State private var revealed: Bool = false

    private let store = APIKeyStore()

    var body: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
            HStack {
                Label("Claude API key", systemImage: "key.fill")
                    .font(.thredBody())
                Spacer()
                if let tail = storedKeyTail {
                    Text("• • • • \(tail)")
                        .font(.thredMono(12))
                        .foregroundStyle(Color.thredMute)
                } else {
                    Text("not set")
                        .font(.thredMono(12))
                        .foregroundStyle(Color.thredMute)
                }
            }

            Group {
                if revealed {
                    TextField("sk-ant-...", text: $entered)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                } else {
                    SecureField("sk-ant-...", text: $entered)
                }
            }
            .font(.thredMono(13))
            .padding(Tokens.Spacing.sm)
            .background(Color.thredSurface)
            .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.card))

            HStack(spacing: Tokens.Spacing.sm) {
                Button { revealed.toggle() } label: {
                    Label(revealed ? "Hide" : "Reveal", systemImage: revealed ? "eye.slash" : "eye")
                        .font(.thredCaption())
                }
                .buttonStyle(.bordered)
                .tint(.thredInk)

                Spacer()

                Button("Save", action: save)
                    .buttonStyle(.borderedProminent)
                    .tint(.thredIndigo)
                    .disabled(entered.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                if storedKeyTail != nil {
                    Button(role: .destructive, action: delete) {
                        Text("Delete")
                    }
                    .buttonStyle(.bordered)
                    .tint(.thredCoral)
                }
            }

            if !status.isEmpty {
                Text(status)
                    .font(.thredCaption())
                    .foregroundStyle(Color.thredMute)
            }

            VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
                Text("Without a key, Thrēd works entirely — every feature falls back to a deterministic on-device implementation. With a key, the five Claude layers activate:")
                    .font(.thredCaption())
                    .foregroundStyle(Color.thredMute)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(alignment: .leading, spacing: 2) {
                    usageRow("Check-in items", detail: "Claude picks which seven items to ask based on your last three days.")
                    usageRow("Network interpretation", detail: "Three plain-language sentences about your symptom network.")
                    usageRow("Clinician PDF", detail: "Clinical summary body, in professional register.")
                    usageRow("Safety classifier", detail: "Triages journal entries that trip the on-device safety filter.")
                    usageRow("Journal entities", detail: "Extracts life events, symptoms, and triggers from free-text (coming in 3B+).")
                }
                .padding(.top, 2)

                Text("The key sits in the iOS Keychain on this device only. It never leaves except on a direct call to api.anthropic.com, and every payload is PII-stripped first.")
                    .font(.thredCaption())
                    .foregroundStyle(Color.thredMute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
        }
        .padding(.vertical, Tokens.Spacing.xs)
        .task { refreshStoredKey() }
    }

    private func usageRow(_ label: String, detail: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Tokens.Spacing.xs) {
            Text("·")
                .font(.thredCaption())
                .foregroundStyle(Color.thredCoral)
            VStack(alignment: .leading, spacing: 1) {
                Text(label)
                    .font(.thredCaption().weight(.medium))
                    .foregroundStyle(Color.thredPrimaryText)
                Text(detail)
                    .font(.thredCaption())
                    .foregroundStyle(Color.thredMute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func save() {
        do {
            try store.saveAnthropic(entered)
            status = "Saved."
            entered = ""
            refreshStoredKey()
        } catch {
            status = "Save failed: \(error)"
        }
    }

    private func delete() {
        do {
            try store.deleteAnthropic()
            status = "Deleted."
            refreshStoredKey()
        } catch {
            status = "Delete failed: \(error)"
        }
    }

    private func refreshStoredKey() {
        do {
            let key = try store.loadAnthropic()
            storedKeyTail = key.flatMap { k in
                k.count >= 4 ? String(k.suffix(4)) : nil
            }
        } catch {
            storedKeyTail = nil
        }
    }
}
