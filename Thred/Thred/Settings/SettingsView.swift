import SwiftUI
import SwiftData
import ThredDesign
import ThredPersistence
import ThredFixtures
import ThredCrypto

struct SettingsView: View {
    @Environment(\.modelContext) private var context
    @Query private var checkIns: [CheckInEntity]
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false

    @State private var confirmingDeletion: Bool = false
    @State private var seedStatus: String? = nil
    @State private var showingShare: Bool = false
    @State private var exportedDataURL: URL? = nil

    var body: some View {
        NavigationStack {
            List {
                Section("About") {
                    row(label: "Version", value: "0.1.0 — hackathon build")
                    row(label: "Data on device", value: "\(checkIns.count) check-ins")
                    row(label: "Network calls", value: "Claude API only, after sanitisation")
                }

                Section("Claude API") {
                    APIKeyRow()
                }

                Section("Your data") {
                    Button {
                        showingShare = true
                    } label: {
                        Label("Share with clinician", systemImage: "square.and.arrow.up.on.square")
                    }
                    NavigationLink {
                        DataExplanationView()
                    } label: {
                        Label("How your data is stored", systemImage: "lock.shield")
                    }
                    Button {
                        exportAllAsJSON()
                    } label: {
                        Label("Export all data as JSON", systemImage: "doc.text")
                    }
                    Button(role: .destructive) {
                        confirmingDeletion = true
                    } label: {
                        Label("Delete all check-ins", systemImage: "trash")
                    }
                }

                Section("Dev tools") {
                    Button {
                        loadDemoSeed()
                    } label: {
                        Label("Load 28-day demo seed", systemImage: "square.and.arrow.down")
                    }
                    if let seedStatus {
                        Text(seedStatus).font(.thredCaption()).foregroundStyle(Color.thredMute)
                    }
                    Button(role: .destructive) {
                        hasCompletedOnboarding = false
                    } label: {
                        Label("Reset onboarding", systemImage: "arrow.counterclockwise")
                    }
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .confirmationDialog(
                "Delete every check-in on this device?",
                isPresented: $confirmingDeletion,
                titleVisibility: .visible
            ) {
                Button("Delete everything", role: .destructive) {
                    deleteEverything()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This cannot be undone. Keychain keys and pending shares are untouched.")
            }
            .sheet(isPresented: $showingShare) {
                ShareView()
            }
            .sheet(item: $exportedDataURL) { url in
                ShareLinkSheet(url: url)
            }
        }
    }

    private func exportAllAsJSON() {
        let values = checkIns.map { $0.toValue() }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        do {
            let data = try encoder.encode(values)
            let filename = "thred-export-\(ISO8601DateFormatter().string(from: Date()).replacingOccurrences(of: ":", with: "-")).json"
            let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
            try data.write(to: url)
            exportedDataURL = url
            seedStatus = "Exported \(values.count) check-ins — \(data.count / 1024) KB JSON."
        } catch {
            seedStatus = "Export failed: \(error.localizedDescription)"
        }
    }

    private func row(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.thredBody())
                .foregroundStyle(Color.thredPrimaryText)
            Spacer()
            Text(value)
                .font(.thredMono(12))
                .foregroundStyle(Color.thredMute)
        }
    }

    private func loadDemoSeed() {
        do {
            let seed = try DemoSeed.load()
            for check in seed {
                let entity = CheckInEntity(from: check)
                context.insert(entity)
            }
            try context.save()
            seedStatus = "Loaded \(seed.count) check-ins spanning 28 days."
        } catch {
            seedStatus = "Seed load failed: \(error)"
        }
    }

    private func deleteEverything() {
        do {
            try context.delete(model: CheckInEntity.self)
            try context.save()
            seedStatus = "All check-ins deleted."
        } catch {
            seedStatus = "Delete failed: \(error)"
        }
    }
}

extension URL: Identifiable {
    public var id: String { absoluteString }
}

private struct ShareLinkSheet: View {
    let url: URL
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: Tokens.Spacing.lg) {
                Spacer()
                Label("JSON file ready", systemImage: "doc.text")
                    .font(.thredTitle())
                    .foregroundStyle(Color.thredPrimaryText)
                Text(url.lastPathComponent)
                    .font(.thredMono(12))
                    .foregroundStyle(Color.thredMute)
                ShareLink(item: url) {
                    Label("Share file", systemImage: "square.and.arrow.up")
                        .font(.thredBody())
                        .frame(maxWidth: .infinity, minHeight: Tokens.Layout.minHitTarget)
                }
                .buttonStyle(.borderedProminent)
                .tint(.thredIndigo)
                .foregroundStyle(.white)
                .padding(.horizontal, Tokens.Spacing.lg)
                Spacer()
            }
            .padding(Tokens.Spacing.lg)
            .background(Color.thredBackground)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

private struct DataExplanationView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Tokens.Spacing.md) {
                Text("HOW THIS APP HOLDS YOUR DATA").thredCaptionChrome()
                Text("Your check-ins, journal entries, and network snapshots live in a SwiftData store on this device, protected by the device's own encryption and by Face ID when you open the app.")
                    .font(.thredBody()).foregroundStyle(Color.thredPrimaryText)
                Text("Journal text is never sent to an external service without being sanitised first — emails, phone numbers, names, places, and organisations are replaced by stable placeholders before the API call leaves the device.")
                    .font(.thredBody()).foregroundStyle(Color.thredPrimaryText)
                Text("There is no Thrēd server. There is no user account. There is no analytics SDK. The full source is published under AGPLv3 so anyone can verify this.")
                    .font(.thredBody()).foregroundStyle(Color.thredPrimaryText)
            }
            .padding(Tokens.Spacing.lg)
        }
        .navigationTitle("Your data")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    SettingsView()
        .modelContainer(for: [CheckInEntity.self, NetworkSnapshotEntity.self, ShareEventEntity.self], inMemory: true)
}
