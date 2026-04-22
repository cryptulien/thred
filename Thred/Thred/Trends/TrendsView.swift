import SwiftUI
import SwiftData
import Charts
import ThredDesign
import ThredPersistence

struct TrendsView: View {
    @Query(sort: \CheckInEntity.timestamp) private var all: [CheckInEntity]

    /// Items we plot when available. Subset of the full catalogue — we don't want
    /// 16 tiny charts; we pick the clinically-legible five.
    private let plotted: [SymptomCode] = [.mood, .sleep, .anxiety, .rumination, .energy]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Tokens.Spacing.lg) {
                    header
                    if all.isEmpty {
                        EmptyStateCard(
                            eyebrow: "NO DATA YET",
                            message: "Your trends appear here the moment you save your first check-in."
                        )
                    } else {
                        ForEach(plotted, id: \.self) { code in
                            itemChart(for: code)
                        }
                    }
                }
                .padding(Tokens.Spacing.lg)
            }
            .background(Color.thredBackground.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
            Text(countLabel.uppercased()).thredCaptionChrome()
            Text("Trends")
                .font(.thredTitle())
                .foregroundStyle(Color.thredPrimaryText)
        }
    }

    private var countLabel: String {
        switch all.count {
        case 0: "awaiting your first check-in"
        case 1: "one check-in so far"
        default: "\(all.count) check-ins so far"
        }
    }

    @ViewBuilder
    private func itemChart(for code: SymptomCode) -> some View {
        let series = all.compactMap { entity -> (Date, Double)? in
            let value = entity.toValue()
            guard let score = value.scores[code] else { return nil }
            return (value.timestamp, score)
        }
        if series.isEmpty {
            EmptyView()
        } else {
            VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
                HStack {
                    Text(ItemCatalog.item(for: code)?.label ?? code.rawValue)
                        .font(.thredBody())
                        .foregroundStyle(Color.thredPrimaryText)
                    Spacer()
                    if let last = series.last {
                        Text(String(format: "%.1f", last.1))
                            .font(.thredMono(14))
                            .foregroundStyle(Color.thredPrimaryText)
                    }
                }
                Chart {
                    ForEach(Array(series.enumerated()), id: \.offset) { _, point in
                        PointMark(x: .value("time", point.0), y: .value("score", point.1))
                            .foregroundStyle(Color.thredIndigo)
                            .symbolSize(series.count == 1 ? 80 : 22)
                    }
                    if series.count >= 2 {
                        ForEach(Array(series.enumerated()), id: \.offset) { _, point in
                            LineMark(x: .value("time", point.0), y: .value("score", point.1))
                                .foregroundStyle(Color.thredIndigo.opacity(0.55))
                                .interpolationMethod(.monotone)
                        }
                    }
                }
                .chartYScale(domain: 0...10)
                .chartYAxis {
                    AxisMarks(values: [0, 5, 10]) {
                        AxisValueLabel().foregroundStyle(Color.thredMute)
                        AxisGridLine().foregroundStyle(Color.thredRule)
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 4)) {
                        AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                            .foregroundStyle(Color.thredMute)
                    }
                }
                .frame(height: 96)
                .padding(Tokens.Spacing.md)
                .background(Color.thredSurface)
                .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.card))
            }
        }
    }
}

struct EmptyStateCard: View {
    let eyebrow: String
    let message: String

    var body: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
            Text(eyebrow).thredCaptionChrome()
            Text(message)
                .font(.thredBodyLarge())
                .foregroundStyle(Color.thredMute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Tokens.Spacing.lg)
        .background(Color.thredSurface)
        .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.card))
    }
}

#Preview {
    TrendsView()
        .modelContainer(for: CheckInEntity.self, inMemory: true)
}
