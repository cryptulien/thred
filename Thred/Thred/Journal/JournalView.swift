import SwiftUI
import SwiftData
import ThredDesign
import ThredPersistence
import ThredSanitiser

struct JournalView: View {
    @Query(sort: \CheckInEntity.timestamp, order: .reverse) private var all: [CheckInEntity]
    @State private var showingCrisisResources: Bool = false

    private let formatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEE · MMM d · HH:mm"
        return f
    }()

    private let safetyPreFilter = SafetyPreFilter()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    topBar
                        .padding(.horizontal, 24)
                        .padding(.top, 8)
                    heading
                        .padding(.horizontal, 24)
                        .padding(.top, 16)
                    if all.isEmpty {
                        emptyState
                            .padding(.horizontal, 24)
                            .padding(.top, 24)
                    } else {
                        VStack(spacing: 16) {
                            ForEach(all, id: \.id) { entity in
                                entryCard(for: entity)
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 16)
                    }
                }
                .padding(.bottom, 36)
            }
            .background(Color.thredBackground.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showingCrisisResources) {
                NavigationStack { CrisisResourceView() }
            }
        }
    }

    // MARK: — Top bar

    private var topBar: some View {
        HStack {
            Text("Journal")
                .font(.system(size: 13))
                .foregroundStyle(Color.thredMute)
            Spacer()
            Text("\(all.count) ENTR\(all.count == 1 ? "Y" : "IES")")
                .font(.thredMono(11))
                .foregroundStyle(Color.thredMute)
        }
    }

    // MARK: — Heading

    private var heading: some View {
        Text(headingText)
            .font(.system(size: 28, weight: .regular, design: .serif))
            .foregroundStyle(Color.thredPrimaryText)
    }

    private var headingText: String {
        if all.isEmpty { return "Nothing here yet." }
        let flagged = all.contains { entity in
            guard let j = entity.journal else { return false }
            return safetyPreFilter.trips(j)
        }
        return flagged ? "A thread with a flag." : "A quiet thread."
    }

    // MARK: — Empty state

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("NOTHING RECORDED YET")
                .font(.thredMono(10))
                .tracking(1.4)
                .foregroundStyle(Color.thredMute)
            Text("Your past check-ins appear here with their scores, tags, and journal notes.")
                .font(.thredSerifBody())
                .foregroundStyle(Color.thredPrimaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .overlay(Rectangle().stroke(Color.thredRule, lineWidth: 1))
    }

    // MARK: — Entry card

    @ViewBuilder
    private func entryCard(for entity: CheckInEntity) -> some View {
        let value = entity.toValue()
        let flagged = value.journal.map { safetyPreFilter.trips($0) } ?? false

        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(formatter.string(from: value.timestamp).uppercased())
                    .font(.thredMono(10)).tracking(1.2).foregroundStyle(Color.thredMute)
                Spacer()
                if flagged {
                    Text("FLAGGED · PASSIVE")
                        .font(.thredMono(10)).tracking(1.2).foregroundStyle(Color.thredCoral)
                } else {
                    Text(slotLabel(for: value.timestamp))
                        .font(.thredMono(10)).tracking(1.2).foregroundStyle(Color.thredMute)
                }
            }
            if let journal = value.journal, !journal.isEmpty {
                Text(journal)
                    .font(.thredSerifBody())
                    .foregroundStyle(Color.thredPrimaryText)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text(summaryLine(for: value))
                    .font(.thredSerifBody())
                    .foregroundStyle(Color.thredMute)
                    .italic()
                    .fixedSize(horizontal: false, vertical: true)
            }
            if flagged {
                safetyBanner
            } else if value.lifeEvent != nil || !value.scores.isEmpty {
                mutedChipRow(for: value)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .overlay(Rectangle().stroke(Color.thredRule, lineWidth: 1))
    }

    private var safetyBanner: some View {
        Button {
            showingCrisisResources = true
        } label: {
            HStack(alignment: .top, spacing: 0) {
                Rectangle()
                    .fill(Color.thredCoral)
                    .frame(width: 3)
                VStack(alignment: .leading, spacing: 4) {
                    Text("SAFETY CHECK")
                        .font(.thredMono(10)).tracking(1.4).foregroundStyle(Color.thredCoral)
                    Group {
                        Text("Thrēd detected passive ideation. You're not alone — tap for ") +
                        Text("crisis resources").foregroundColor(Color.thredCoral).bold() +
                        Text(" or reach your clinician.")
                    }
                    .font(.system(size: 12.5))
                    .foregroundStyle(Color.thredPrimaryText)
                    .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
            }
            .background(Color.thredCoral.opacity(0.08))
        }
        .buttonStyle(.plain)
    }

    private func mutedChipRow(for value: CheckIn) -> some View {
        HStack(spacing: 6) {
            if let event = value.lifeEvent {
                chip(text: eventLabel(event))
            }
            ForEach(orderedScores(value.scores).prefix(3), id: \.0) { (code, _) in
                chip(text: ItemCatalog.item(for: code)?.label ?? code.rawValue)
            }
        }
    }

    private func chip(text: String) -> some View {
        Text(text.uppercased())
            .font(.thredMono(10))
            .tracking(0.6)
            .padding(.horizontal, 9)
            .padding(.vertical, 3)
            .background(Color.thredPaper2)
            .foregroundStyle(Color.thredMute)
    }

    private func slotLabel(for date: Date) -> String {
        let h = Calendar.current.component(.hour, from: date)
        switch h {
        case 5..<12: return "→ MORNING CHECK-IN"
        case 12..<17: return "→ AFTERNOON CHECK-IN"
        case 17..<22: return "→ EVENING CHECK-IN"
        default: return "→ LATE CHECK-IN"
        }
    }

    private func summaryLine(for value: CheckIn) -> String {
        let mood = value.scores[.mood].map { String(format: "%.0f", $0) } ?? "—"
        let sleep = value.scores[.sleep].map { String(format: "%.0f", $0) } ?? "—"
        return "Mood \(mood)/10 · Sleep \(sleep)/10"
    }

    private func orderedScores(_ scores: [SymptomCode: Double]) -> [(SymptomCode, Double)] {
        let preferred: [SymptomCode] = [.mood, .sleep, .anxiety, .rumination, .energy, .concentration, .phq9q9, .social, .anhedonia]
        var rendered: [(SymptomCode, Double)] = []
        for code in preferred {
            if let v = scores[code] { rendered.append((code, v)) }
        }
        return rendered
    }

    private func eventLabel(_ event: LifeEventTag) -> String {
        switch event {
        case .work: "work"
        case .sleep: "sleep"
        case .family: "family"
        case .health: "health"
        case .none: "nothing"
        }
    }
}

#Preview {
    JournalView()
        .modelContainer(for: CheckInEntity.self, inMemory: true)
}
