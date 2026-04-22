import SwiftUI
import SwiftData
import ThredDesign
import ThredPersistence

struct TodayView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \CheckInEntity.timestamp, order: .reverse) private var allCheckIns: [CheckInEntity]

    /// The seven items presented in a daily check-in for MVP. Claude's adaptive
    /// selector (Phase 3B) will rotate the optional items; `mood` and `sleep` stay.
    /// Each item comes from `ItemCatalog` with its full clinical prompt + anchors.
    private let askedCodes: [SymptomCode] = [
        .mood,
        .sleep,
        .anxiety,
        .rumination,
        .energy,
        .concentration,
        .phq9q9,  // self-worth
    ]

    @State private var scores: [SymptomCode: Double] = [:]
    @State private var selectedLifeEvent: LifeEventTag? = nil
    @State private var journal: String = ""
    @State private var saveStatus: SaveStatus = .idle

    enum SaveStatus: Equatable {
        case idle
        case saved(Date)
        case error(String)
    }

    private var alreadyCheckedInToday: Bool {
        guard let first = todayCheckIns.first else { return false }
        return Calendar.current.isDateInToday(first.timestamp)
    }

    private var todayCheckIns: [CheckInEntity] {
        let startOfDay = Calendar.current.startOfDay(for: Date())
        return allCheckIns.filter { $0.timestamp >= startOfDay }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Tokens.Spacing.lg) {
                    header
                    ForEach(askedCodes, id: \.self) { code in
                        if let item = ItemCatalog.item(for: code) {
                            ClinicalSlider(
                                item: item,
                                value: Binding(
                                    get: { scores[code] ?? defaultScore(for: item) },
                                    set: { scores[code] = $0 }
                                )
                            )
                        }
                    }
                    lifeEventSection
                    journalSection
                    saveButton
                    if !todayCheckIns.isEmpty {
                        todaySummary
                    }
                }
                .padding(Tokens.Spacing.lg)
            }
            .background(Color.thredBackground.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: — Sections

    private var header: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
            Text(Date().formatted(date: .complete, time: .omitted).uppercased())
                .thredCaptionChrome()
            Text(alreadyCheckedInToday ? "You've checked in today." : "How is this moment?")
                .font(.thredTitle())
                .foregroundStyle(Color.thredPrimaryText)
            if alreadyCheckedInToday {
                Text("You can revise or add a note below. Saving again records a second entry.")
                    .font(.thredBody())
                    .foregroundStyle(Color.thredMute)
            } else {
                Text("Takes under two minutes. Nothing leaves this device unless you choose.")
                    .font(.thredBody())
                    .foregroundStyle(Color.thredMute)
            }
        }
    }

    private var lifeEventSection: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
            Text("LIFE EVENT").thredCaptionChrome()
            FlowLayout(spacing: Tokens.Spacing.sm) {
                ForEach(LifeEventTag.allCases, id: \.self) { tag in
                    Button {
                        selectedLifeEvent = selectedLifeEvent == tag ? nil : tag
                    } label: {
                        Text(labelFor(tag))
                            .font(.thredBody())
                            .padding(.horizontal, Tokens.Spacing.md)
                            .padding(.vertical, Tokens.Spacing.sm)
                            .foregroundStyle(selectedLifeEvent == tag ? Color.white : Color.thredPrimaryText)
                            .background(
                                Capsule().fill(selectedLifeEvent == tag ? Color.thredIndigo : Color.thredSurface)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Life event: \(labelFor(tag))")
                }
            }
        }
    }

    private var journalSection: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
            Text("JOURNAL").thredCaptionChrome()
            TextField(
                "A note. Optional. Stays on this device.",
                text: $journal,
                axis: .vertical
            )
            .font(.thredBody())
            .lineLimit(3...6)
            .padding(Tokens.Spacing.md)
            .background(Color.thredSurface)
            .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.card))
        }
    }

    private var saveButton: some View {
        VStack(spacing: Tokens.Spacing.sm) {
            if case .error(let message) = saveStatus {
                Text(message)
                    .font(.thredCaption())
                    .foregroundStyle(Color.thredCoral)
            } else if case .saved = saveStatus {
                Text("Saved. Your trends and network have updated.")
                    .font(.thredCaption())
                    .foregroundStyle(Color.thredMute)
            }
            Button(action: save) {
                Text(alreadyCheckedInToday ? "Save another check-in" : "Save check-in")
                    .font(.thredBody())
                    .frame(maxWidth: .infinity, minHeight: Tokens.Layout.minHitTarget)
            }
            .buttonStyle(.borderedProminent)
            .tint(.thredIndigo)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.card))
        }
    }

    private var todaySummary: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
            Divider().background(Color.thredRule)
            Text("EARLIER TODAY").thredCaptionChrome()
            ForEach(todayCheckIns, id: \.id) { entity in
                let value = entity.toValue()
                HStack(spacing: Tokens.Spacing.md) {
                    Text(value.timestamp.formatted(date: .omitted, time: .shortened))
                        .font(.thredMono(12))
                        .foregroundStyle(Color.thredMute)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: Tokens.Spacing.sm) {
                            ForEach(askedCodes, id: \.self) { code in
                                if let v = value.scores[code] {
                                    scoreChip(label: ItemCatalog.item(for: code)?.label ?? code.rawValue, value: v)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private func scoreChip(label: String, value: Double) -> some View {
        VStack(spacing: 0) {
            Text(String(format: "%.0f", value))
                .font(.thredMono(14))
                .foregroundStyle(Color.thredPrimaryText)
            Text(label.prefix(6).uppercased())
                .font(.thredMono(8))
                .tracking(Tokens.Tracking.caption)
                .foregroundStyle(Color.thredMute)
        }
        .frame(minWidth: 40)
        .padding(.vertical, 4)
        .padding(.horizontal, 6)
        .background(Color.thredSurface)
        .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.card))
    }

    // MARK: — Helpers

    /// Sensible neutral default so the user never starts on "very low" by accident.
    /// For `higherBetter` items, 5 sits in the middle. For `higherWorse`, start low (2)
    /// so a silent tap-save doesn't record fake high anxiety.
    private func defaultScore(for item: ClinicalItem) -> Double {
        switch item.direction {
        case .higherIsBetter: 5
        case .higherIsWorse: 2
        }
    }

    private func save() {
        let clamped = scores.mapValues { max(0, min(10, $0)) }
        // Make sure every asked item has a value — users who didn't touch a slider
        // still get its neutral default recorded. This prevents sparse rows that
        // break the Engine estimation.
        var completeScores: [SymptomCode: Double] = [:]
        for code in askedCodes {
            if let item = ItemCatalog.item(for: code) {
                completeScores[code] = clamped[code] ?? defaultScore(for: item)
            }
        }

        let check = CheckIn(
            timestamp: Date(),
            scores: completeScores,
            lifeEvent: selectedLifeEvent,
            journal: journal.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : journal
        )
        let entity = CheckInEntity(from: check)
        context.insert(entity)
        do {
            try context.save()
            saveStatus = .saved(Date())
            // Reset neutral defaults for the next entry.
            scores = [:]
            selectedLifeEvent = nil
            journal = ""
        } catch {
            saveStatus = .error("Save failed: \(error.localizedDescription)")
        }
    }

    private func labelFor(_ tag: LifeEventTag) -> String {
        switch tag {
        case .work:   "Work"
        case .sleep:  "Sleep"
        case .family: "Family"
        case .health: "Health"
        case .none:   "Nothing notable"
        }
    }
}

// MARK: — Clinical slider row

private struct ClinicalSlider: View {
    let item: ClinicalItem
    @Binding var value: Double

    var body: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
            HStack(alignment: .firstTextBaseline) {
                Text(item.promptText)
                    .font(.thredBody())
                    .foregroundStyle(Color.thredPrimaryText)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: Tokens.Spacing.md)
                Text(String(format: "%.0f", value))
                    .font(.thredMono(18))
                    .foregroundStyle(Color.thredPrimaryText)
                    .accessibilityHidden(true)
            }
            Slider(value: $value, in: 0...10, step: 1)
                .tint(item.direction == .higherIsWorse ? .thredCoral : .thredIndigo)
                .accessibilityLabel(item.promptText)
                .accessibilityValue("\(Int(value)) out of 10. Zero means \(item.lowAnchor). Ten means \(item.highAnchor).")
            HStack {
                Text(item.lowAnchor).font(.thredCaption()).foregroundStyle(Color.thredMute)
                Spacer()
                Text(item.highAnchor).font(.thredCaption()).foregroundStyle(Color.thredMute)
            }
        }
        .padding(Tokens.Spacing.md)
        .background(Color.thredSurface)
        .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.card))
    }
}

/// Lightweight flow layout for chips — wraps onto multiple lines.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var totalHeight: CGFloat = 0
        var lineWidth: CGFloat = 0
        var lineHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if lineWidth + size.width > maxWidth, lineWidth > 0 {
                totalHeight += lineHeight + spacing
                lineWidth = 0
                lineHeight = 0
            }
            lineWidth += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }
        totalHeight += lineHeight
        return CGSize(width: maxWidth == .infinity ? lineWidth : maxWidth, height: totalHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var lineHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX, x > bounds.minX {
                x = bounds.minX
                y += lineHeight + spacing
                lineHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: .unspecified)
            x += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }
    }
}

#Preview {
    TodayView()
        .modelContainer(for: CheckInEntity.self, inMemory: true)
}
