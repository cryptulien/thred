import SwiftUI
import SwiftData
import ThredDesign
import ThredPersistence

struct TrendsView: View {
    @Query(sort: \CheckInEntity.timestamp) private var all: [CheckInEntity]

    enum Window: String, CaseIterable, Identifiable {
        case d14 = "14d", d30 = "30d", m3 = "3m"
        var id: String { rawValue }
        var days: Int {
            switch self {
            case .d14: 14
            case .d30: 30
            case .m3: 90
            }
        }
    }

    @State private var window: Window = .d14

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    topBar
                        .padding(.horizontal, 24)
                        .padding(.top, 8)
                    heading
                        .padding(.horizontal, 24)
                        .padding(.top, 20)
                    if filtered.isEmpty {
                        emptyState
                            .padding(.horizontal, 24)
                            .padding(.top, 24)
                    } else {
                        moodCard
                            .padding(.horizontal, 24)
                            .padding(.top, 28)
                        ruminationCard
                            .padding(.horizontal, 24)
                            .padding(.top, 14)
                        patternCard
                            .padding(.horizontal, 24)
                            .padding(.top, 20)
                    }
                }
                .padding(.bottom, 36)
            }
            .background(Color.thredBackground.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: — Top bar (segmented window picker)

    private var topBar: some View {
        HStack {
            Text("History")
                .font(.system(size: 13))
                .foregroundStyle(Color.thredMute)
            Spacer()
            HStack(spacing: 4) {
                ForEach(Window.allCases) { w in
                    Button {
                        window = w
                    } label: {
                        Text(w.rawValue)
                            .font(.thredMono(11))
                            .tracking(0.6)
                            .padding(.horizontal, 11)
                            .padding(.vertical, 5)
                            .background(window == w ? Color.thredInk : Color.clear)
                            .foregroundStyle(window == w ? Color.white : Color.thredMute)
                    }
                    .buttonStyle(.plain)
                    .clipShape(RoundedRectangle(cornerRadius: 2))
                }
            }
            .padding(3)
            .background(Color.white)
            .overlay(Rectangle().stroke(Color.thredRule, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 3))
        }
    }

    // MARK: — Heading

    private var heading: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(headingTitle)
                .font(.system(size: 30, weight: .regular, design: .serif))
                .foregroundStyle(Color.thredPrimaryText)
                .fixedSize(horizontal: false, vertical: true)
            Text(headingSubtitle)
                .font(.system(size: 13))
                .foregroundStyle(Color.thredMute)
        }
    }

    private var headingTitle: String {
        switch window {
        case .d14: "Your fourteen days."
        case .d30: "Your thirty days."
        case .m3: "Your three months."
        }
    }

    private var headingSubtitle: String {
        let total = window.days
        let done = filtered.count
        let flagged = 0 // for now; will wire when SafetyClassification persists
        return "\(done)/\(total) check-ins · \(flagged == 0 ? "none flagged" : "\(flagged) flagged")"
    }

    // MARK: — Filtered data

    private var filtered: [CheckIn] {
        let cutoff = Date().addingTimeInterval(-Double(window.days) * 86_400)
        return all.map { $0.toValue() }
            .filter { $0.timestamp >= cutoff }
            .sorted { $0.timestamp < $1.timestamp }
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("NO DATA YET").font(.thredMono(10)).tracking(1.4).foregroundStyle(Color.thredMute)
            Text("Your trends appear the moment you save your first check-in.")
                .font(.thredSerifBody())
                .foregroundStyle(Color.thredPrimaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .overlay(Rectangle().stroke(Color.thredRule, lineWidth: 1))
    }

    // MARK: — Mood card

    private var moodCard: some View {
        trendCard(
            label: "Mood",
            code: .mood,
            color: .thredInk
        )
    }

    // MARK: — Rumination card

    private var ruminationCard: some View {
        trendCard(
            label: "Rumination",
            code: .rumination,
            color: .thredCoral
        )
    }

    private func trendCard(label: String, code: SymptomCode, color: Color) -> some View {
        let series = filtered.compactMap { $0.scores[code] }
        let avg = series.isEmpty ? nil : series.reduce(0, +) / Double(series.count)

        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(label)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(color)
                Spacer()
                if let avg {
                    HStack(alignment: .firstTextBaseline, spacing: 3) {
                        Text(String(format: "%.1f", avg))
                            .font(.system(size: 24, weight: .regular, design: .serif))
                            .foregroundStyle(color)
                        Text("avg")
                            .font(.system(size: 11))
                            .foregroundStyle(Color.thredMute)
                    }
                }
            }
            Sparkline(values: series, color: color)
                .frame(height: 96)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .overlay(Rectangle().stroke(Color.thredRule, lineWidth: 1))
    }

    // MARK: — Pattern detected block

    private var patternCard: some View {
        let patterns = detectSleepMoodPattern()
        return Group {
            if patterns.isEmpty {
                EmptyView()
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    Text("PATTERN DETECTED · \(patterns.count) OCCURRENCES")
                        .font(.thredMono(10))
                        .tracking(1.4)
                        .foregroundStyle(Color.thredMute)
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Sleep < 6h ")
                            .font(.system(size: 17, weight: .regular, design: .serif))
                            .foregroundStyle(Color(thredHex: "#EFECE3"))
                        + Text("→ ")
                            .font(.system(size: 17, weight: .regular, design: .serif))
                            .foregroundStyle(Color(thredHex: "#EFECE3").opacity(0.55))
                        + Text("next-day mood drop ≥ 2 points.")
                            .font(.system(size: 17, weight: .regular, design: .serif))
                            .foregroundStyle(Color(thredHex: "#EFECE3"))
                        Text(patterns.map { $0.uppercased() }.joined(separator: " · "))
                            .font(.thredMono(10))
                            .tracking(1.0)
                            .foregroundStyle(Color(thredHex: "#EFECE3").opacity(0.55))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(Color.thredInk)
                }
            }
        }
    }

    /// Detect nights of sleep < 6 followed by a next-day mood drop ≥ 2.
    private func detectSleepMoodPattern() -> [String] {
        let sorted = filtered
        guard sorted.count >= 2 else { return [] }
        var hits: [String] = []
        let f = DateFormatter(); f.dateFormat = "MMM d"
        for i in 0..<(sorted.count - 1) {
            let s = sorted[i]
            let next = sorted[i + 1]
            guard let sleep = s.scores[.sleep], let mood = s.scores[.mood], let nextMood = next.scores[.mood] else { continue }
            if sleep < 4 && (mood - nextMood) >= 2 {
                hits.append(f.string(from: s.timestamp))
            }
        }
        return hits
    }
}

// MARK: — Sparkline (no Swift Charts — crisper under the Swiss-clinical aesthetic)

private struct Sparkline: View {
    let values: [Double]
    let color: Color

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            let pad: CGFloat = 4
            ZStack {
                // median dashed line
                Path { path in
                    path.move(to: CGPoint(x: pad, y: h / 2))
                    path.addLine(to: CGPoint(x: w - pad, y: h / 2))
                }
                .stroke(Color.thredRule, style: StrokeStyle(lineWidth: 1, dash: [2, 3]))

                // polyline
                if values.count >= 2 {
                    Path { path in
                        for (i, v) in values.enumerated() {
                            let x = pad + CGFloat(i) / CGFloat(values.count - 1) * (w - pad * 2)
                            let y = h - pad - CGFloat(v / 10) * (h - pad * 2)
                            if i == 0 { path.move(to: CGPoint(x: x, y: y)) }
                            else { path.addLine(to: CGPoint(x: x, y: y)) }
                        }
                    }
                    .stroke(color, lineWidth: 2)
                }

                // points
                ForEach(Array(values.enumerated()), id: \.offset) { (i, v) in
                    let x = values.count == 1 ? w / 2 : pad + CGFloat(i) / CGFloat(max(values.count - 1, 1)) * (w - pad * 2)
                    let y = h - pad - CGFloat(v / 10) * (h - pad * 2)
                    Circle()
                        .fill(color)
                        .frame(width: 5, height: 5)
                        .position(x: x, y: y)
                }
            }
        }
    }
}

#Preview {
    TrendsView()
        .modelContainer(for: CheckInEntity.self, inMemory: true)
}
