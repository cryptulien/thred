import SwiftUI
import Charts
import ThredDesign
import ThredPersistence

struct NodeDetailSheet: View {
    let node: NodeSelection
    let checkIns: [CheckIn]
    let adjacency: [[Double]]
    let nodes: [NetworkViewModel.Node]

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Tokens.Spacing.lg) {
                    header
                    trendCard
                    connectionsSection
                    factsSection
                }
                .padding(Tokens.Spacing.lg)
            }
            .background(Color.thredBackground.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    // MARK: — Header

    private var header: some View {
        let item = ItemCatalog.item(for: node.node.code)
        return VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
            Text((item?.source ?? "").uppercased())
                .thredCaptionChrome()
            Text(item?.label ?? node.node.code.rawValue)
                .font(.thredTitle())
                .foregroundStyle(Color.thredPrimaryText)
            Text(item?.promptText ?? "")
                .font(.thredBodyLarge())
                .foregroundStyle(Color.thredMute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: — Trend card

    private var series: [(Date, Double)] {
        checkIns
            .sorted { $0.timestamp < $1.timestamp }
            .compactMap { ci -> (Date, Double)? in
                guard let score = ci.scores[node.node.code] else { return nil }
                return (ci.timestamp, score)
            }
    }

    private var trendCard: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
            HStack {
                Text("TREND · LAST \(series.count)").thredCaptionChrome()
                Spacer()
                if let last = series.last {
                    HStack(spacing: 4) {
                        Text(String(format: "%.0f", last.1))
                            .font(.thredMono(18))
                            .foregroundStyle(Color.thredPrimaryText)
                        Text("/ 10")
                            .font(.thredMono(10))
                            .foregroundStyle(Color.thredMute)
                    }
                }
            }

            if series.isEmpty {
                Text("No data for this item yet.")
                    .font(.thredCaption())
                    .foregroundStyle(Color.thredMute)
                    .frame(maxWidth: .infinity, minHeight: 96, alignment: .center)
                    .background(Color.thredSurface)
                    .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.card))
            } else {
                Chart {
                    ForEach(Array(series.enumerated()), id: \.offset) { _, point in
                        PointMark(x: .value("time", point.0), y: .value("score", point.1))
                            .foregroundStyle(Color.thredIndigo)
                            .symbolSize(series.count == 1 ? 80 : 24)
                    }
                    if series.count >= 2 {
                        ForEach(Array(series.enumerated()), id: \.offset) { _, point in
                            LineMark(x: .value("time", point.0), y: .value("score", point.1))
                                .foregroundStyle(Color.thredIndigo.opacity(0.55))
                                .interpolationMethod(.monotone)
                        }
                        // Faint band between min and max for shape at a glance.
                        let values = series.map { $0.1 }
                        if let minV = values.min(), let maxV = values.max(), maxV > minV {
                            RectangleMark(
                                xStart: .value("start", series.first!.0),
                                xEnd: .value("end", series.last!.0),
                                yStart: .value("min", minV),
                                yEnd: .value("max", maxV)
                            )
                            .foregroundStyle(Color.thredIndigo.opacity(0.06))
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
                .frame(height: 120)
                .padding(Tokens.Spacing.md)
                .background(Color.thredSurface)
                .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.card))
            }

            statsRow
        }
    }

    private var statsRow: some View {
        let values = series.map { $0.1 }
        let first = values.first
        let last = values.last
        let mean = values.isEmpty ? nil : values.reduce(0, +) / Double(values.count)
        let minV = values.min()
        let maxV = values.max()

        return HStack(spacing: Tokens.Spacing.md) {
            stat(label: "FIRST", value: first)
            stat(label: "LAST", value: last)
            stat(label: "MEAN", value: mean)
            stat(label: "MIN", value: minV)
            stat(label: "MAX", value: maxV)
        }
    }

    private func stat(label: String, value: Double?) -> some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.thredMono(9))
                .tracking(Tokens.Tracking.caption)
                .foregroundStyle(Color.thredMute)
            Text(value.map { String(format: "%.1f", $0) } ?? "—")
                .font(.thredMono(13))
                .foregroundStyle(Color.thredPrimaryText)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: — Connections

    private struct Connection: Identifiable {
        let id: Int
        let label: String
        let weight: Double
    }

    private var topConnections: [Connection] {
        let idx = node.index
        guard idx < adjacency.count else { return [] }
        return adjacency[idx].enumerated()
            .filter { $0.offset != idx && abs($0.element) > 0.01 }
            .sorted { abs($0.element) > abs($1.element) }
            .prefix(4)
            .compactMap { (offset, weight) in
                guard offset < nodes.count else { return nil }
                return Connection(id: offset, label: nodes[offset].label, weight: weight)
            }
    }

    private var connectionsSection: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
            Text("STRONGEST CONNECTIONS").thredCaptionChrome()
            if topConnections.isEmpty {
                Text("No meaningful edges yet. Edges emerge as more check-ins accumulate.")
                    .font(.thredCaption())
                    .foregroundStyle(Color.thredMute)
                    .padding(Tokens.Spacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.thredSurface)
                    .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.card))
            } else {
                VStack(spacing: Tokens.Spacing.xs) {
                    ForEach(topConnections) { conn in
                        connectionRow(conn)
                    }
                }
            }
        }
    }

    private func connectionRow(_ conn: Connection) -> some View {
        let magnitude = min(1.0, abs(conn.weight))
        return HStack(spacing: Tokens.Spacing.md) {
            Text(conn.label)
                .font(.thredBody())
                .foregroundStyle(Color.thredPrimaryText)
                .frame(width: 110, alignment: .leading)
            GeometryReader { proxy in
                ZStack(alignment: conn.weight >= 0 ? .leading : .trailing) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.thredRule)
                        .frame(height: 6)
                    RoundedRectangle(cornerRadius: 2)
                        .fill(conn.weight >= 0 ? Color.thredIndigo : Color.thredCoral)
                        .frame(width: proxy.size.width * magnitude, height: 6)
                }
                .frame(maxHeight: .infinity, alignment: .center)
            }
            .frame(height: 14)
            Text(String(format: "%+.2f", conn.weight))
                .font(.thredMono(12))
                .foregroundStyle(Color.thredPrimaryText)
                .frame(width: 48, alignment: .trailing)
        }
    }

    // MARK: — Facts

    private var factsSection: some View {
        let item = ItemCatalog.item(for: node.node.code)
        let direction: String = (item?.direction == .higherIsWorse)
            ? "Higher score means more symptom burden"
            : "Higher score means better state"
        let centralityRank = 1 + nodes
            .enumerated()
            .sorted { $0.element.normalisedCentrality > $1.element.normalisedCentrality }
            .firstIndex { $0.offset == node.index }!

        return VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
            Text("FACTS").thredCaptionChrome()
            fact("Direction", direction)
            fact("Centrality rank", "#\(centralityRank) of \(nodes.count)")
            fact("Anchors", "\(item?.lowAnchor ?? "—") → \(item?.highAnchor ?? "—")")
            fact("Source", item?.source ?? "—")
        }
    }

    private func fact(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label.uppercased())
                .font(.thredMono(9))
                .tracking(Tokens.Tracking.caption)
                .foregroundStyle(Color.thredMute)
            Text(value)
                .font(.thredCaption())
                .foregroundStyle(Color.thredPrimaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Tokens.Spacing.sm)
        .background(Color.thredSurface)
        .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.card))
    }
}
