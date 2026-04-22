import SwiftUI
import SwiftData
import ThredDesign
import ThredPersistence

struct TodayView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \CheckInEntity.timestamp, order: .reverse) private var allCheckIns: [CheckInEntity]

    @State private var mood: Double = 5
    @State private var sleep: Double = 5
    @State private var rumination: Double = 5
    @State private var selectedLifeEvent: LifeEventTag? = nil
    @State private var journal: String = ""
    @State private var saveError: String? = nil

    private var todayCheckIns: [CheckInEntity] {
        let startOfDay = Calendar.current.startOfDay(for: Date())
        return allCheckIns.filter { $0.timestamp >= startOfDay }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Tokens.Spacing.lg) {
                    header
                    symptomSliders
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
            .navigationTitle("Today")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: — Sections

    private var header: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
            Text(Date().formatted(date: .complete, time: .omitted).uppercased())
                .thredCaptionChrome()
            Text("How is this moment?")
                .font(.thredTitle())
                .foregroundStyle(Color.thredPrimaryText)
        }
    }

    private var symptomSliders: some View {
        VStack(spacing: Tokens.Spacing.md) {
            SymptomSlider(title: "Mood",       value: $mood,       low: "Low",       high: "High")
            SymptomSlider(title: "Sleep",      value: $sleep,      low: "Poor",      high: "Deep")
            SymptomSlider(title: "Rumination", value: $rumination, low: "Absent",    high: "Constant")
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
            if let saveError {
                Text(saveError)
                    .font(.thredCaption())
                    .foregroundStyle(Color.thredCoral)
            }
            Button(action: save) {
                Text("Save check-in")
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
                    HStack(spacing: Tokens.Spacing.sm) {
                        ForEach([SymptomCode.mood, .sleep, .rumination], id: \.self) { code in
                            if let v = value.scores[code] {
                                scoreChip(label: String(code.rawValue.prefix(3)).uppercased(), value: v)
                            }
                        }
                    }
                }
            }
        }
    }

    private func scoreChip(label: String, value: Double) -> some View {
        VStack(spacing: 0) {
            Text(String(format: "%.1f", value))
                .font(.thredMono(14))
                .foregroundStyle(Color.thredPrimaryText)
            Text(label)
                .font(.thredMono(9))
                .tracking(Tokens.Tracking.caption)
                .foregroundStyle(Color.thredMute)
        }
        .frame(minWidth: 36)
    }

    // MARK: — Actions

    private func save() {
        let check = CheckIn(
            timestamp: Date(),
            scores: [.mood: mood, .sleep: sleep, .rumination: rumination],
            lifeEvent: selectedLifeEvent,
            journal: journal.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : journal
        )
        let entity = CheckInEntity(from: check)
        context.insert(entity)
        do {
            try context.save()
            saveError = nil
            // Reset slider defaults to 5, clear journal.
            mood = 5; sleep = 5; rumination = 5
            selectedLifeEvent = nil
            journal = ""
        } catch {
            saveError = "Save failed: \(error.localizedDescription)"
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

/// A minimal slider row with 0–10 scale and left/right anchor labels.
private struct SymptomSlider: View {
    let title: String
    @Binding var value: Double
    let low: String
    let high: String

    var body: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
            HStack {
                Text(title)
                    .font(.thredBody())
                    .foregroundStyle(Color.thredPrimaryText)
                Spacer()
                Text(String(format: "%.0f", value))
                    .font(.thredMono(16))
                    .foregroundStyle(Color.thredPrimaryText)
                    .accessibilityHidden(true)
            }
            Slider(value: $value, in: 0...10, step: 1)
                .tint(.thredIndigo)
                .accessibilityValue(Text("\(Int(value)) out of 10"))
            HStack {
                Text(low).font(.thredCaption()).foregroundStyle(Color.thredMute)
                Spacer()
                Text(high).font(.thredCaption()).foregroundStyle(Color.thredMute)
            }
        }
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
