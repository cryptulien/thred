import SwiftUI
import SwiftData
import UIKit
import ThredDesign
import ThredPersistence
import ThredLLM
import ThredCrypto

struct ShareView: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \CheckInEntity.timestamp) private var all: [CheckInEntity]

    @State private var windowChoice: WindowChoice = .month
    @State private var includeJournal: Bool = true
    @State private var pdfURL: URL? = nil
    @State private var qrImage: UIImage? = nil
    @State private var qrPayloadString: String? = nil
    @State private var status: String = ""
    @State private var isBuilding: Bool = false

    enum WindowChoice: String, CaseIterable, Identifiable {
        case week, twoWeeks = "2 weeks", month = "4 weeks"
        var id: String { rawValue }
        var days: Int {
            switch self {
            case .week: 7
            case .twoWeeks: 14
            case .month: 28
            }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Tokens.Spacing.lg) {
                    header
                    windowPicker
                    togglesSection
                    actions
                    if let pdfURL {
                        pdfPreview(url: pdfURL)
                    }
                    if let qrImage {
                        qrSection(image: qrImage)
                    }
                    if !status.isEmpty {
                        Text(status)
                            .font(.thredCaption())
                            .foregroundStyle(Color.thredMute)
                    }
                    privacyFooter
                }
                .padding(Tokens.Spacing.lg)
            }
            .background(Color.thredBackground.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
            Text("SHARE WITH A CLINICIAN").thredCaptionChrome()
            Text("One encrypted page. Expires in 24 hours.")
                .font(.thredTitle())
                .foregroundStyle(Color.thredPrimaryText)
                .fixedSize(horizontal: false, vertical: true)
            Text("Thrēd generates a clinical summary on this device and seals it with AES-256. The recipient scans the QR code on their screen to decrypt it — the key is never uploaded.")
                .font(.thredBody())
                .foregroundStyle(Color.thredMute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var windowPicker: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
            Text("TIME WINDOW").thredCaptionChrome()
            Picker("Window", selection: $windowChoice) {
                ForEach(WindowChoice.allCases) { choice in
                    Text(choice.rawValue.capitalized).tag(choice)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    private var togglesSection: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
            Text("INCLUDE").thredCaptionChrome()
            Toggle(isOn: $includeJournal) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Journal excerpts").font(.thredBody()).foregroundStyle(Color.thredPrimaryText)
                    Text("Up to three sanitised quotes. Names, places, and contacts are replaced by placeholders on this device before inclusion.")
                        .font(.thredCaption()).foregroundStyle(Color.thredMute)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .tint(.thredIndigo)
        }
    }

    private var actions: some View {
        VStack(spacing: Tokens.Spacing.sm) {
            Button(action: buildReport) {
                HStack {
                    if isBuilding { ProgressView().controlSize(.small) }
                    Text(isBuilding ? "Building…" : "Build report")
                        .font(.thredBody())
                }
                .frame(maxWidth: .infinity, minHeight: Tokens.Layout.minHitTarget)
            }
            .buttonStyle(.borderedProminent)
            .tint(.thredIndigo)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.card))
            .disabled(isBuilding)

            if let pdfURL {
                ShareLink(item: pdfURL) {
                    Label("Export PDF", systemImage: "square.and.arrow.up")
                        .font(.thredBody())
                        .frame(maxWidth: .infinity, minHeight: Tokens.Layout.minHitTarget)
                }
                .buttonStyle(.bordered)
                .tint(.thredInk)
            }
        }
    }

    private func pdfPreview(url: URL) -> some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
            Text("PREVIEW").thredCaptionChrome()
            PDFPreviewRepresentable(url: url)
                .frame(height: 320)
                .background(Color.thredSurface)
                .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.card))
        }
    }

    private func qrSection(image: UIImage) -> some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
            Text("KEY · QR CODE").thredCaptionChrome()
            HStack(alignment: .top, spacing: Tokens.Spacing.md) {
                Image(uiImage: image)
                    .interpolation(.none)
                    .resizable()
                    .aspectRatio(1, contentMode: .fit)
                    .frame(width: 140, height: 140)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.card))
                VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
                    Text("Clinician scans this code on their device. The key and nonce are in the QR itself — the encrypted blob is transported separately (AirDrop, email, USB). Our relay, when built, never sees either.")
                        .font(.thredCaption())
                        .foregroundStyle(Color.thredMute)
                        .fixedSize(horizontal: false, vertical: true)
                    if let qrPayloadString {
                        Text(qrPayloadString.prefix(56) + (qrPayloadString.count > 56 ? "…" : ""))
                            .font(.thredMono(9))
                            .foregroundStyle(Color.thredMute)
                            .lineLimit(1)
                    }
                }
            }
        }
    }

    private var privacyFooter: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
            Label("On-device · AES-256-GCM · no server copy", systemImage: "lock.shield")
                .font(.thredCaption())
                .foregroundStyle(Color.thredMute)
        }
    }

    // MARK: — Actions

    private func buildReport() {
        isBuilding = true
        status = ""
        pdfURL = nil
        qrImage = nil
        qrPayloadString = nil

        Task {
            let now = Date()
            let window = DateInterval(
                start: now.addingTimeInterval(-Double(windowChoice.days * 86_400)),
                end: now
            )
            let checkIns = all.map { $0.toValue() }
            var report = PreConsultReportBuilder.build(from: checkIns, window: window)
            if !includeJournal { report.trimJournal() }

            // Try Claude for the prose body; fall back to deterministic.
            let body: String
            if let client = ClaudeServiceProvider.shared.client(),
               let text = await claudeRender(report: report, client: client) {
                body = text
            } else {
                body = PreConsultReportRenderer.renderDeterministic(report)
            }

            do {
                let url = try PDFRenderer.render(report: report, markdown: body)
                let pdfData = try Data(contentsOf: url)
                let envelope = try ShareEnvelope.seal(pdfData)
                let payloadString = envelope.qrPayload.encoded
                let qr = QRImageGenerator.generate(for: payloadString, side: 512)
                await MainActor.run {
                    self.pdfURL = url
                    self.qrImage = qr
                    self.qrPayloadString = payloadString
                    self.status = "Report built. \(pdfData.count / 1024) KB encrypted payload."
                    self.isBuilding = false
                }
            } catch {
                await MainActor.run {
                    self.status = "Report build failed: \(error.localizedDescription)"
                    self.isBuilding = false
                }
            }
        }
    }

    private func claudeRender(report: PreConsultReport, client: ClaudeClient) async -> String? {
        guard let prompt = try? PromptLoader.load(.preConsultReportWriter) else { return nil }
        let payload: [String: Any] = [
            "window": [
                "start": ISO8601DateFormatter().string(from: report.window.start),
                "end": ISO8601DateFormatter().string(from: report.window.end),
            ],
            "adherence": report.adherenceRate,
            "total_check_ins": report.totalCheckIns,
            "trend_summary": report.trendLines.map { line in
                [
                    "label": line.label,
                    "first": line.first,
                    "last": line.last,
                    "delta": line.delta,
                    "direction": line.direction.rawValue,
                ] as [String: Any]
            },
            "network": report.networkSummary.map { ["hub": $0.hubLabel, "top_edges": $0.topEdges] } ?? [:],
            "events": report.events.map { ["date": ISO8601DateFormatter().string(from: $0.date), "label": $0.label] },
            "journal_extracts": report.journalExcerpts.map { ["date": ISO8601DateFormatter().string(from: $0.date), "text": $0.sanitisedText] },
        ]
        guard let data = try? JSONSerialization.data(withJSONObject: payload),
              let userText = String(data: data, encoding: .utf8) else { return nil }
        let raw = try? await client.generate(prompt: prompt, userText: userText)
        return raw?.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

private extension PreConsultReport {
    mutating func trimJournal() {
        self.journalExcerpts = []
    }
}

// MARK: — PDF preview UIViewRepresentable

import PDFKit

struct PDFPreviewRepresentable: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.document = PDFDocument(url: url)
        view.autoScales = true
        view.backgroundColor = .clear
        return view
    }

    func updateUIView(_ uiView: PDFView, context: Context) {
        if uiView.document?.documentURL != url {
            uiView.document = PDFDocument(url: url)
        }
    }
}

// MARK: — QR code generator

import CoreImage
import CoreImage.CIFilterBuiltins

enum QRImageGenerator {
    static func generate(for string: String, side: CGFloat) -> UIImage? {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(string.utf8)
        filter.correctionLevel = "M"
        guard let output = filter.outputImage else { return nil }
        let scaleX = side / output.extent.size.width
        let scaleY = side / output.extent.size.height
        let transformed = output.transformed(by: CGAffineTransform(scaleX: scaleX, y: scaleY))
        let context = CIContext()
        guard let cgImage = context.createCGImage(transformed, from: transformed.extent) else { return nil }
        return UIImage(cgImage: cgImage)
    }
}

#Preview {
    ShareView()
        .modelContainer(for: CheckInEntity.self, inMemory: true)
}
