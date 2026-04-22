import SwiftUI
import SwiftData
import ThredDesign
import ThredPersistence
import ThredSanitiser

struct TodayView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \CheckInEntity.timestamp, order: .reverse) private var allCheckIns: [CheckInEntity]

    @State private var askedCodes: [SymptomCode] = [
        .mood, .sleep, .anxiety, .rumination, .energy, .concentration, .phq9q9
    ]
    @State private var scores: [SymptomCode: Double] = [:]
    @State private var selectedLifeEvent: LifeEventTag? = nil
    @State private var journal: String = ""
    @State private var journalOpen: Bool = false
    @State private var saveStatus: SaveStatus = .idle
    @State private var showingCrisisResources: Bool = false
    @State private var isLoadingItems: Bool = false

    private let safetyPreFilter = SafetyPreFilter()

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
                VStack(alignment: .leading, spacing: 0) {
                    topBar
                        .padding(.horizontal, 24)
                        .padding(.top, 8)
                    headline
                        .padding(.horizontal, 24)
                        .padding(.top, 28)
                    sliders
                        .padding(.horizontal, 24)
                        .padding(.top, 32)
                    lifeEventRow
                        .padding(.horizontal, 24)
                        .padding(.top, 24)
                    journalSection
                        .padding(.horizontal, 24)
                        .padding(.top, journalOpen ? 16 : 12)
                    saveButton
                        .padding(.horizontal, 24)
                        .padding(.top, 20)
                    journalHint
                        .padding(.horizontal, 24)
                        .padding(.top, 14)
                    if !todayCheckIns.isEmpty {
                        earlierToday
                            .padding(.horizontal, 24)
                            .padding(.top, 24)
                    }
                }
                .padding(.bottom, 36)
            }
            .background(Color.thredBackground.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showingCrisisResources) {
                NavigationStack { CrisisResourceView() }
            }
            .task { await loadAdaptiveItems() }
        }
    }

    // MARK: — Top bar (date + day of window)

    private var topBar: some View {
        HStack {
            Text(contextualDateLabel)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color.thredMute)
            Spacer()
            Text(dayOfWindowLabel)
                .font(.thredMono(11))
                .foregroundStyle(Color.thredMute)
        }
    }

    private var contextualDateLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE · MMMM d · "
        let timeOfDay = Calendar.current.component(.hour, from: Date())
        let slot: String = {
            switch timeOfDay {
            case 5..<12: "morning"
            case 12..<17: "afternoon"
            case 17..<22: "evening"
            default: "night"
            }
        }()
        return formatter.string(from: Date()) + slot
    }

    private var dayOfWindowLabel: String {
        let total = 28
        let used = allCheckIns.count
        let index = min(total, used + (alreadyCheckedInToday ? 0 : 1))
        return "DAY \(index) / \(total)"
    }

    // MARK: — Headline

    private var headline: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("CHECK-IN · 00:45")
                .font(.thredMono(10))
                .tracking(1.4)
                .foregroundStyle(Color.thredCoral)
            Text(alreadyCheckedInToday ? "You've checked in today." : "How is it, right now?")
                .font(.system(size: 32, weight: .regular, design: .serif))
                .foregroundStyle(Color.thredPrimaryText)
                .fixedSize(horizontal: false, vertical: true)
            Text(alreadyCheckedInToday
                 ? "Save another if something shifted."
                 : "Items picked by pattern. Slide to answer.")
                .font(.system(size: 13))
                .foregroundStyle(Color.thredMute)
        }
    }

    // MARK: — Sliders

    private var sliders: some View {
        VStack(spacing: 0) {
            Rectangle().fill(Color.thredRule).frame(height: 1).padding(.bottom, 24)
            ForEach(askedCodes, id: \.self) { code in
                if let item = ItemCatalog.item(for: code) {
                    ClinicalRow(
                        item: item,
                        value: Binding(
                            get: { scores[code] ?? defaultScore(for: item) },
                            set: { scores[code] = $0 }
                        )
                    )
                    .padding(.bottom, 26)
                }
            }
        }
    }

    private func defaultScore(for item: ClinicalItem) -> Double {
        switch item.direction {
        case .higherIsBetter: 5
        case .higherIsWorse: 2
        }
    }

    // MARK: — Life event row

    private var lifeEventRow: some View {
        HStack(spacing: 8) {
            ForEach(LifeEventTag.allCases, id: \.self) { tag in
                Button {
                    selectedLifeEvent = selectedLifeEvent == tag ? nil : tag
                } label: {
                    Text(labelFor(tag).lowercased())
                        .font(.system(size: 12, weight: .regular, design: .monospaced))
                        .tracking(0.3)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 7)
                        .background(
                            Rectangle()
                                .fill(selectedLifeEvent == tag
                                      ? Color.thredCoral.opacity(0.14)
                                      : Color.thredInk.opacity(0.05))
                        )
                        .foregroundStyle(selectedLifeEvent == tag ? Color.thredCoral : Color.thredMute)
                        .overlay(
                            Rectangle().stroke(
                                selectedLifeEvent == tag ? Color.thredCoral.opacity(0.35) : Color.clear,
                                lineWidth: 1
                            )
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Life event: \(labelFor(tag))")
            }
        }
    }

    // MARK: — Journal

    @ViewBuilder
    private var journalSection: some View {
        if journalOpen {
            VStack(alignment: .leading, spacing: 8) {
                Text("JOURNAL").font(.thredMono(10)).tracking(1.4).foregroundStyle(Color.thredMute)
                TextField(
                    "A note. Optional. Stays on this device.",
                    text: $journal,
                    axis: .vertical
                )
                .font(.system(size: 16, weight: .regular, design: .serif))
                .lineLimit(3...6)
                .padding(14)
                .background(Color.white)
                .overlay(Rectangle().stroke(Color.thredRule, lineWidth: 1))
            }
        }
    }

    private var journalHint: some View {
        Button {
            withAnimation { journalOpen.toggle() }
        } label: {
            Text(journalOpen
                 ? "Tap to hide journal"
                 : "Tap + journal to add a note")
                .font(.system(size: 12))
                .foregroundStyle(Color.thredMute)
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .buttonStyle(.plain)
    }

    // MARK: — Save

    private var saveButton: some View {
        Button(action: save) {
            Text(alreadyCheckedInToday ? "Save another check-in" : "Save check-in")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color.white)
                .frame(maxWidth: .infinity, minHeight: 52)
        }
        .background(Color.thredInk)
        .clipShape(RoundedRectangle(cornerRadius: 3))
    }

    private func save() {
        let clamped = scores.mapValues { max(0, min(10, $0)) }
        var completeScores: [SymptomCode: Double] = [:]
        for code in askedCodes {
            if let item = ItemCatalog.item(for: code) {
                completeScores[code] = clamped[code] ?? defaultScore(for: item)
            }
        }
        let trimmedJournal = journal.trimmingCharacters(in: .whitespacesAndNewlines)
        let check = CheckIn(
            timestamp: Date(),
            scores: completeScores,
            lifeEvent: selectedLifeEvent,
            journal: trimmedJournal.isEmpty ? nil : trimmedJournal
        )
        let entity = CheckInEntity(from: check)
        context.insert(entity)
        do {
            try context.save()
            saveStatus = .saved(Date())
            scores = [:]
            selectedLifeEvent = nil
            journal = ""
            journalOpen = false
            if !trimmedJournal.isEmpty, safetyPreFilter.trips(trimmedJournal) {
                showingCrisisResources = true
                Task { await runSafetyClassifier(journalText: trimmedJournal) }
            }
        } catch {
            saveStatus = .error("Save failed: \(error.localizedDescription)")
        }
    }

    private func runSafetyClassifier(journalText: String) async {
        guard let client = ClaudeServiceProvider.shared.client() else { return }
        _ = try? await SafetyClassification.classify(journalText, client: client)
    }

    private func loadAdaptiveItems() async {
        guard !alreadyCheckedInToday else { return }
        guard let client = ClaudeServiceProvider.shared.client() else { return }
        isLoadingItems = true
        let recent = Array(allCheckIns.prefix(9)).map { $0.toValue() }
        let picked = await AdaptiveItemSelection.select(from: recent, client: client)
        await MainActor.run {
            self.askedCodes = picked
            self.scores = [:]
            self.isLoadingItems = false
        }
    }

    private func labelFor(_ tag: LifeEventTag) -> String {
        switch tag {
        case .work:   "work"
        case .sleep:  "sleep"
        case .family: "family"
        case .health: "health"
        case .none:   "nothing"
        }
    }

    // MARK: — Earlier today

    private var earlierToday: some View {
        VStack(alignment: .leading, spacing: 10) {
            Rectangle().fill(Color.thredRule).frame(height: 1)
            Text("EARLIER TODAY")
                .font(.thredMono(10)).tracking(1.4).foregroundStyle(Color.thredMute)
            ForEach(todayCheckIns, id: \.id) { entity in
                let value = entity.toValue()
                HStack(alignment: .firstTextBaseline, spacing: 14) {
                    Text(value.timestamp.formatted(date: .omitted, time: .shortened))
                        .font(.thredMono(11))
                        .foregroundStyle(Color.thredMute)
                    if let mood = value.scores[.mood] {
                        Text("MOOD \(String(format: "%.0f", mood))")
                            .font(.thredMono(11))
                            .foregroundStyle(Color.thredPrimaryText)
                    }
                    if let rum = value.scores[.rumination] {
                        Text("RUM \(String(format: "%.0f", rum))")
                            .font(.thredMono(11))
                            .foregroundStyle(Color.thredCoral)
                    }
                    Spacer()
                }
            }
        }
    }
}

// MARK: — Clinical slider row (mockup-exact)

struct ClinicalRow: View {
    let item: ClinicalItem
    @Binding var value: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(item.label)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(Color.thredPrimaryText)
                Spacer()
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(String(format: "%.0f", value))
                        .font(.system(size: 28, weight: .regular, design: .serif))
                        .foregroundStyle(item.direction == .higherIsWorse ? Color.thredCoral : Color.thredPrimaryText)
                    Text("/10")
                        .font(.system(size: 14))
                        .foregroundStyle(Color.thredMute)
                }
            }
            // Track + handle
            SliderTrack(value: $value, accent: item.direction == .higherIsWorse ? Color.thredCoral : Color.thredInk)
            HStack {
                Text(item.lowAnchor.uppercased())
                    .font(.thredMono(10)).tracking(0.6).foregroundStyle(Color.thredMute)
                Spacer()
                Text(item.highAnchor.uppercased())
                    .font(.thredMono(10)).tracking(0.6).foregroundStyle(Color.thredMute)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(item.promptText)
        .accessibilityValue("\(Int(value)) out of 10. Zero means \(item.lowAnchor). Ten means \(item.highAnchor).")
    }
}

/// Custom thin slider track with a white outlined handle, matching the mockup.
struct SliderTrack: View {
    @Binding var value: Double
    let accent: Color

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let ratio = CGFloat(max(0, min(1, value / 10)))
            ZStack(alignment: .leading) {
                Rectangle().fill(Color.thredRule).frame(height: 4)
                Rectangle().fill(accent).frame(width: width * ratio, height: 4)
                Circle()
                    .fill(Color.white)
                    .frame(width: 20, height: 20)
                    .overlay(Circle().stroke(accent, lineWidth: 2))
                    .shadow(color: Color.black.opacity(0.08), radius: 3, y: 2)
                    .offset(x: width * ratio - 10)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        let ratio = max(0, min(1, gesture.location.x / width))
                        value = (ratio * 10).rounded()
                    }
            )
        }
        .frame(height: 20)
    }
}

#Preview {
    TodayView()
        .modelContainer(for: CheckInEntity.self, inMemory: true)
}
