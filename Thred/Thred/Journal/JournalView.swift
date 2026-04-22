import SwiftUI
import SwiftData
import ThredDesign
import ThredPersistence

struct JournalView: View {
    @Query(sort: \CheckInEntity.timestamp, order: .reverse) private var all: [CheckInEntity]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Tokens.Spacing.lg) {
                    header
                    if all.isEmpty {
                        EmptyStateCard(
                            eyebrow: "NOTHING RECORDED YET",
                            message: "Your past check-ins appear here. Scores, any life-event tag, and journal notes are all kept on this device."
                        )
                    } else {
                        ForEach(grouped, id: \.0) { (dayLabel, entries) in
                            section(title: dayLabel, entries: entries)
                        }
                    }
                }
                .padding(Tokens.Spacing.lg)
            }
            .background(Color.thredBackground.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: — Header

    private var header: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
            Text(countLabel.uppercased()).thredCaptionChrome()
            Text("Journal")
                .font(.thredTitle())
                .foregroundStyle(Color.thredPrimaryText)
        }
    }

    private var countLabel: String {
        switch all.count {
        case 0: "nothing yet"
        case 1: "one check-in"
        default: "\(all.count) check-ins · most recent first"
        }
    }

    // MARK: — Grouping

    private var grouped: [(String, [CheckInEntity])] {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        formatter.timeStyle = .none
        var bucket: [String: [CheckInEntity]] = [:]
        var order: [String] = []
        for entity in all {
            let key = formatter.string(from: entity.timestamp).uppercased()
            if bucket[key] == nil {
                order.append(key)
                bucket[key] = []
            }
            bucket[key]?.append(entity)
        }
        return order.map { ($0, bucket[$0]!) }
    }

    // MARK: — Section

    @ViewBuilder
    private func section(title: String, entries: [CheckInEntity]) -> some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
            Text(title).thredCaptionChrome()
            ForEach(entries, id: \.id) { entity in
                entryCard(for: entity)
            }
        }
    }

    @ViewBuilder
    private func entryCard(for entity: CheckInEntity) -> some View {
        let value = entity.toValue()
        VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
            HStack {
                Text(value.timestamp.formatted(date: .omitted, time: .shortened))
                    .font(.thredMono(12))
                    .foregroundStyle(Color.thredMute)
                    .accessibilityLabel("Time: \(value.timestamp.formatted(date: .omitted, time: .shortened))")
                if let event = value.lifeEvent {
                    Text(eventLabel(event).uppercased())
                        .font(.thredMono(10))
                        .tracking(Tokens.Tracking.caption)
                        .padding(.horizontal, Tokens.Spacing.sm)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(Color.thredIndigo.opacity(0.1)))
                        .foregroundStyle(Color.thredIndigo)
                        .accessibilityLabel("Life event: \(eventLabel(event))")
                }
                Spacer()
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Tokens.Spacing.sm) {
                    ForEach(orderedScores(value.scores), id: \.0) { (code, score) in
                        scoreChip(label: ItemCatalog.item(for: code)?.label ?? code.rawValue, value: score)
                    }
                }
            }
            if let journal = value.journal, !journal.isEmpty {
                Text(journal)
                    .font(.thredBody())
                    .foregroundStyle(Color.thredPrimaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Tokens.Spacing.md)
        .background(Color.thredSurface)
        .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.card))
    }

    private func orderedScores(_ scores: [SymptomCode: Double]) -> [(SymptomCode, Double)] {
        let preferred: [SymptomCode] = [.mood, .sleep, .anxiety, .rumination, .energy, .concentration, .phq9q9, .social, .anhedonia]
        var rendered: [(SymptomCode, Double)] = []
        for code in preferred {
            if let v = scores[code] { rendered.append((code, v)) }
        }
        for (code, v) in scores where !rendered.contains(where: { $0.0 == code }) {
            rendered.append((code, v))
        }
        return rendered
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
        .background(Color.thredBackground)
        .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.card))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(Int(value)) out of 10")
    }

    private func eventLabel(_ event: LifeEventTag) -> String {
        switch event {
        case .work: "Work"
        case .sleep: "Sleep"
        case .family: "Family"
        case .health: "Health"
        case .none: "Nothing notable"
        }
    }
}

#Preview {
    JournalView()
        .modelContainer(for: CheckInEntity.self, inMemory: true)
}
