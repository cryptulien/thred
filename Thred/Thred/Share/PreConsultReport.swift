import Foundation
import ThredPersistence
import ThredEngine
import ThredSanitiser

/// A patient-authored one-page clinical summary. Computed locally from the
/// SwiftData store; optionally augmented by Claude's `PreConsultReportWriter`
/// prompt to produce the prose body.
struct PreConsultReport: Sendable {
    let window: DateInterval
    let generatedAt: Date
    let adherenceRate: Double          // 0...1
    let totalCheckIns: Int
    let trendLines: [TrendLine]
    let networkSummary: NetworkSummary?
    let events: [DatedEvent]
    var journalExcerpts: [JournalExcerpt]
    /// Claude's Markdown body. nil means we never called Claude; we render our
    /// own deterministic fallback in that case.
    var markdownBody: String?

    struct TrendLine: Sendable {
        let code: SymptomCode
        let label: String
        let first: Double
        let last: Double
        /// Positive delta means the rating went up. Whether that's good or bad
        /// depends on `direction` on the underlying `ClinicalItem`.
        let delta: Double
        let direction: SymptomDirection
    }

    struct NetworkSummary: Sendable {
        let hubLabel: String
        let topEdges: [String]
    }

    struct DatedEvent: Sendable {
        let date: Date
        let label: String
    }

    struct JournalExcerpt: Sendable {
        let date: Date
        let sanitisedText: String
    }
}

/// Builds a PreConsultReport from a list of persisted CheckIn values.
/// Pure function — no UI, no SwiftData, no Claude. Unit-testable once the
/// mapping layer is stable enough.
enum PreConsultReportBuilder {

    static func build(
        from checkIns: [CheckIn],
        window: DateInterval
    ) -> PreConsultReport {
        let filtered = checkIns
            .filter { window.contains($0.timestamp) }
            .sorted { $0.timestamp < $1.timestamp }
        let expectedDays = max(Int(window.duration / 86_400), 1)
        let adherence = Double(filtered.count) / Double(expectedDays)

        let trendCodes: [SymptomCode] = [.mood, .sleep, .anxiety, .rumination, .energy, .concentration, .phq9q9]
        let trends = trendCodes.compactMap { code -> PreConsultReport.TrendLine? in
            let series = filtered.compactMap { $0.scores[code] }
            guard series.count >= 2, let item = ItemCatalog.item(for: code) else { return nil }
            return PreConsultReport.TrendLine(
                code: code,
                label: item.label,
                first: series.first!,
                last: series.last!,
                delta: series.last! - series.first!,
                direction: item.direction
            )
        }

        // Network — only if we have ≥ 10 observations.
        var network: PreConsultReport.NetworkSummary? = nil
        if filtered.count >= 10 {
            let participating: [SymptomCode] = [.mood, .sleep, .anxiety, .rumination, .energy]
            let matrix = filtered.map { c in participating.map { c.scores[$0] ?? 5.0 } }
            let result = MLVar.estimate(matrix)
            let strengths = Centrality.strength(result.contemporaneous)
            if let hubIdx = strengths.indices.max(by: { strengths[$0] < strengths[$1] }) {
                let hubCode = participating[hubIdx]
                let hubLabel = ItemCatalog.item(for: hubCode)?.label ?? hubCode.rawValue
                // top 2 strongest incident edges to the hub
                let neighbours: [(Int, Double)] = (0..<participating.count)
                    .filter { $0 != hubIdx }
                    .map { ($0, abs(result.contemporaneous[hubIdx][$0])) }
                    .sorted { $0.1 > $1.1 }
                    .prefix(2)
                    .map { ($0.0, $0.1) }
                let topEdgeLabels = neighbours.compactMap { idx, _ -> String? in
                    let code = participating[idx]
                    return ItemCatalog.item(for: code)?.label
                }
                network = .init(hubLabel: hubLabel, topEdges: topEdgeLabels)
            }
        }

        let events = filtered.compactMap { check -> PreConsultReport.DatedEvent? in
            guard let tag = check.lifeEvent else { return nil }
            return .init(date: check.timestamp, label: eventLabel(tag))
        }

        let sanitiser = Sanitiser()
        let excerpts: [PreConsultReport.JournalExcerpt] = filtered
            .compactMap { check -> PreConsultReport.JournalExcerpt? in
                guard let j = check.journal, !j.isEmpty else { return nil }
                let sanitised = sanitiser.sanitise(j).text
                return .init(date: check.timestamp, sanitisedText: sanitised)
            }
            .suffix(3) // last three
            .map { $0 }

        return PreConsultReport(
            window: window,
            generatedAt: Date(),
            adherenceRate: min(1, max(0, adherence)),
            totalCheckIns: filtered.count,
            trendLines: trends,
            networkSummary: network,
            events: events,
            journalExcerpts: excerpts,
            markdownBody: nil
        )
    }

    private static func eventLabel(_ event: LifeEventTag) -> String {
        switch event {
        case .work: "Work"
        case .sleep: "Sleep"
        case .family: "Family"
        case .health: "Health"
        case .none: "Nothing notable"
        }
    }
}

/// Deterministic Markdown rendering when Claude is unavailable.
/// Produces the same section structure the `PreConsultReportWriter` prompt
/// asks for, populated from the local report object.
enum PreConsultReportRenderer {

    static func renderDeterministic(_ report: PreConsultReport) -> String {
        var lines: [String] = []
        lines.append("## Overview")
        let windowString = dateRange(report.window)
        lines.append("Patient self-report over \(windowString). Adherence \(Int((report.adherenceRate * 100).rounded()))% (\(report.totalCheckIns) check-ins).")
        lines.append("")

        lines.append("## Trends")
        if report.trendLines.isEmpty {
            lines.append("- Not enough data to compute movement.")
        } else {
            for trend in report.trendLines {
                let sign = trend.delta > 0 ? "+" : ""
                let arrow: String
                switch trend.direction {
                case .higherIsBetter:
                    arrow = trend.delta > 0 ? " (improving)" : (trend.delta < 0 ? " (worsening)" : "")
                case .higherIsWorse:
                    arrow = trend.delta > 0 ? " (worsening)" : (trend.delta < 0 ? " (improving)" : "")
                }
                lines.append("- **\(trend.label)**: \(format(trend.first)) → \(format(trend.last)) (Δ \(sign)\(format(trend.delta)))\(arrow)")
            }
        }
        lines.append("")

        lines.append("## Network")
        if let network = report.networkSummary {
            let edgeList = network.topEdges.isEmpty ? "various items" : network.topEdges.joined(separator: " and ")
            lines.append("Central node: **\(network.hubLabel)**, most strongly connected to \(edgeList).")
        } else {
            lines.append("Insufficient data for a full vector-autoregressive network (requires ≥ 10 observations). Preliminary pairwise correlations are available in-app.")
        }
        lines.append("")

        lines.append("## Events and adherence")
        lines.append("- \(report.totalCheckIns) check-ins out of \(Int(report.window.duration / 86_400)) possible days (\(Int((report.adherenceRate * 100).rounded()))% adherence).")
        if report.events.isEmpty {
            lines.append("- No life events tagged.")
        } else {
            for event in report.events {
                let date = event.date.formatted(date: .abbreviated, time: .omitted)
                lines.append("- \(date): \(event.label)")
            }
        }
        lines.append("")

        if !report.journalExcerpts.isEmpty {
            lines.append("## Patient-reported excerpts")
            for excerpt in report.journalExcerpts {
                let date = excerpt.date.formatted(date: .abbreviated, time: .omitted)
                lines.append("- _\(date)_: \"\(excerpt.sanitisedText)\"")
            }
        }

        return lines.joined(separator: "\n")
    }

    private static func format(_ value: Double) -> String { String(format: "%.1f", value) }

    private static func dateRange(_ interval: DateInterval) -> String {
        let f = DateFormatter()
        f.dateFormat = "MMM d"
        return "\(f.string(from: interval.start)) – \(f.string(from: interval.end))"
    }
}
