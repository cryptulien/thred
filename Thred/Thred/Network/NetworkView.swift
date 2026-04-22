import SwiftUI
import SwiftData
import ThredDesign
import ThredPersistence
import ThredEngine

struct NetworkView: View {
    @Query(sort: \CheckInEntity.timestamp) private var all: [CheckInEntity]

    /// Items that participate in the network view. Same five as the trend charts.
    private let participating: [SymptomCode] = [.mood, .sleep, .anxiety, .rumination, .energy]

    /// Minimum observations before we attempt the full sequential mlVAR.
    /// Under this threshold we fall back to raw pairwise correlations with heavy shrinkage.
    private let fullEstimationThreshold = 10

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Tokens.Spacing.lg) {
                    header
                    if all.isEmpty {
                        EmptyStateCard(
                            eyebrow: "NO DATA YET",
                            message: "Your personal network appears here the moment you save your first check-in. It becomes estimable after roughly ten."
                        )
                    } else {
                        canvas
                        explainer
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
            Text(stateLabel.uppercased()).thredCaptionChrome()
            Text("Network")
                .font(.thredTitle())
                .foregroundStyle(Color.thredPrimaryText)
        }
    }

    private var stateLabel: String {
        switch all.count {
        case 0: "awaiting data"
        case ..<fullEstimationThreshold: "building · \(all.count) / ~\(fullEstimationThreshold) check-ins"
        default: "\(all.count) check-ins · estimable"
        }
    }

    // MARK: — Canvas

    private var canvas: some View {
        let model = buildNetworkModel()
        return NetworkCanvasView(model: model)
            .aspectRatio(1, contentMode: .fit)
            .padding(Tokens.Spacing.md)
            .background(Color.thredSurface)
            .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.card))
    }

    // MARK: — Explainer

    private var explainer: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
            Text("HOW TO READ").thredCaptionChrome()
            Text(explainerCopy)
                .font(.thredBody())
                .foregroundStyle(Color.thredPrimaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var explainerCopy: String {
        if all.count < fullEstimationThreshold {
            return "Nodes are the symptoms you've already rated. Edges grow in as correlations emerge across check-ins. The graph sharpens after about ten check-ins, when we estimate the full vector-autoregressive network."
        } else {
            return "Each node is a symptom you've rated. Edge thickness is the partial correlation between two nodes, controlling for the others — a small coral node is the network's most central symptom. This network was estimated with mlVAR on this device."
        }
    }

    // MARK: — Model building

    private func buildNetworkModel() -> NetworkViewModel {
        let matrix: [[Double]] = all.map { entity in
            let value = entity.toValue()
            return participating.map { value.scores[$0] ?? 5.0 }
        }
        let p = participating.count
        let adjacency: [[Double]]
        let centrality: [Double]

        if matrix.count >= fullEstimationThreshold {
            let result = MLVar.estimate(matrix)
            adjacency = result.contemporaneous
            centrality = Centrality.strength(result.contemporaneous)
        } else if matrix.count >= 2 {
            // Fallback for the cold-start period: pairwise Pearson correlations with
            // aggressive shrinkage (multiply by n / fullEstimationThreshold) so edges
            // only harden when there's enough signal. Produces a sensible living graph
            // from the very first check-in pair.
            let corr = pearsonMatrix(matrix)
            let shrink = Double(matrix.count) / Double(fullEstimationThreshold)
            adjacency = corr.map { row in row.map { $0 * shrink } }
            centrality = Centrality.strength(adjacency)
        } else {
            adjacency = Array(repeating: Array(repeating: 0.0, count: p), count: p)
            centrality = Array(repeating: 0.0, count: p)
        }

        // Assign a circular layout — it's deterministic, looks intentional, and the
        // design-system.md §4 prohibits post-settle jiggle. Force-directed layout can
        // come in Phase 3C when we have the time budget to tune damping.
        let nodes: [NetworkViewModel.Node] = participating.enumerated().map { (i, code) in
            let angle = 2 * .pi * Double(i) / Double(p) - .pi / 2
            let item = ItemCatalog.item(for: code)
            return .init(
                code: code,
                label: item?.label ?? code.rawValue,
                normalisedCentrality: normaliseCentrality(centrality, i: i),
                angle: angle
            )
        }

        var edges: [NetworkViewModel.Edge] = []
        for i in 0..<p {
            for j in (i + 1)..<p {
                let weight = adjacency[i][j]
                if abs(weight) < 0.05 { continue }
                edges.append(.init(from: i, to: j, weight: weight))
            }
        }

        // Hub = index of max centrality, or nil if all near zero.
        let maxC = centrality.max() ?? 0
        let hubIndex: Int? = maxC > 0.01 ? centrality.firstIndex(of: maxC) : nil

        return .init(
            nodes: nodes,
            edges: edges,
            hubIndex: hubIndex,
            isPreliminary: matrix.count < fullEstimationThreshold
        )
    }

    private func normaliseCentrality(_ c: [Double], i: Int) -> Double {
        let maxC = c.max() ?? 0
        return maxC == 0 ? 0 : c[i] / maxC
    }

    /// Pearson correlation matrix for p columns of `matrix`. Sample size < 2 returns zeros.
    private func pearsonMatrix(_ matrix: [[Double]]) -> [[Double]] {
        let n = matrix.count
        let p = matrix.first?.count ?? 0
        var out = Array(repeating: Array(repeating: 0.0, count: p), count: p)
        guard n >= 2 else { return out }
        var means = Array(repeating: 0.0, count: p)
        for j in 0..<p {
            means[j] = matrix.map { $0[j] }.reduce(0, +) / Double(n)
        }
        var stds = Array(repeating: 0.0, count: p)
        for j in 0..<p {
            let sqDev = matrix.map { pow($0[j] - means[j], 2) }.reduce(0, +)
            stds[j] = sqrt(sqDev / Double(max(n - 1, 1)))
        }
        for i in 0..<p {
            for j in i..<p {
                if stds[i] == 0 || stds[j] == 0 {
                    out[i][j] = 0; out[j][i] = 0
                    continue
                }
                var cov = 0.0
                for k in 0..<n {
                    cov += (matrix[k][i] - means[i]) * (matrix[k][j] - means[j])
                }
                cov /= Double(max(n - 1, 1))
                let r = cov / (stds[i] * stds[j])
                let clamped = max(-1, min(1, r))
                out[i][j] = (i == j) ? 0 : clamped
                out[j][i] = out[i][j]
            }
        }
        return out
    }
}

// MARK: — View model

struct NetworkViewModel {
    struct Node { let code: SymptomCode; let label: String; let normalisedCentrality: Double; let angle: Double }
    struct Edge { let from: Int; let to: Int; let weight: Double }
    let nodes: [Node]
    let edges: [Edge]
    let hubIndex: Int?
    let isPreliminary: Bool
}

// MARK: — Canvas drawing

struct NetworkCanvasView: View {
    let model: NetworkViewModel

    var body: some View {
        Canvas { context, size in
            let centre = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = min(size.width, size.height) * 0.38
            let positions: [CGPoint] = model.nodes.map { node in
                CGPoint(
                    x: centre.x + radius * CGFloat(cos(node.angle)),
                    y: centre.y + radius * CGFloat(sin(node.angle))
                )
            }

            // Edges first, so nodes sit on top.
            for edge in model.edges {
                let a = positions[edge.from]
                let b = positions[edge.to]
                var path = Path()
                path.move(to: a)
                path.addLine(to: b)
                let thickness = CGFloat(Tokens.Network.edgeMinWidth
                    + (Tokens.Network.edgeMaxWidth - Tokens.Network.edgeMinWidth) * abs(edge.weight))
                let opacity = Tokens.Network.edgeOpacityMin
                    + (Tokens.Network.edgeOpacityMax - Tokens.Network.edgeOpacityMin) * abs(edge.weight)
                context.stroke(
                    path,
                    with: .color(Color.thredInk.opacity(opacity)),
                    style: StrokeStyle(lineWidth: thickness)
                )
            }

            // Nodes
            for (i, node) in model.nodes.enumerated() {
                let nodeRadius = Tokens.Network.nodeRadiusMin
                    + (Tokens.Network.nodeRadiusMax - Tokens.Network.nodeRadiusMin) * CGFloat(node.normalisedCentrality)
                let rect = CGRect(
                    x: positions[i].x - nodeRadius,
                    y: positions[i].y - nodeRadius,
                    width: nodeRadius * 2,
                    height: nodeRadius * 2
                )
                let circle = Path(ellipseIn: rect)
                if i == model.hubIndex {
                    context.fill(circle, with: .color(Color.thredCoral))
                } else {
                    context.fill(circle, with: .color(Color.thredBackground))
                    context.stroke(circle, with: .color(Color.thredInk), lineWidth: Tokens.Network.nodeStrokeWidth)
                }

                let text = Text(node.label)
                    .font(.system(size: 11, weight: .medium, design: .default))
                    .foregroundStyle(i == model.hubIndex ? Color.white : Color.thredInk)
                context.draw(text, at: CGPoint(x: positions[i].x, y: positions[i].y + nodeRadius + 10))
            }
        }
        .drawingGroup()
        .accessibilityElement()
        .accessibilityLabel(accessibilityLabel)
    }

    private var accessibilityLabel: String {
        if model.isPreliminary {
            return "Preliminary network based on \(model.nodes.count) symptom nodes. \(model.edges.count) edges visible."
        }
        let hubName = model.hubIndex.flatMap { model.nodes[$0].label } ?? "undetermined"
        return "Estimated network with hub at \(hubName). \(model.edges.count) edges visible across \(model.nodes.count) nodes."
    }
}

#Preview {
    NetworkView()
        .modelContainer(for: CheckInEntity.self, inMemory: true)
}
