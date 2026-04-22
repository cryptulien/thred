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

            Text("Your key is stored in the iOS Keychain on this device only. It is never written to disk unencrypted and never leaves the device except on a direct call to api.anthropic.com.")
                .font(.thredCaption())
                .foregroundStyle(Color.thredMute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, Tokens.Spacing.xs)
        .task { refreshStoredKey() }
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
