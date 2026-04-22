import SwiftUI
import SwiftData
import ThredDesign
import ThredPersistence
import ThredEngine

struct NetworkView: View {
    @Query(sort: \CheckInEntity.timestamp) private var all: [CheckInEntity]

    /// Items that participate in the network view.
    /// Six items matches the mockup (numbered 01–06 in the diagram).
    private let participating: [SymptomCode] = [.mood, .sleep, .rumination, .anxiety, .energy, .social]
    private let fullEstimationThreshold = 10

    @State private var interpretation: String? = nil
    @State private var isInterpreting: Bool = false
    @State private var interpretationError: String? = nil
    @State private var selectedNodeIndex: Int? = nil
    @State private var spotlightedIndex: Int? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    topBar
                    heading
                        .padding(.horizontal, Tokens.Spacing.lg)
                        .padding(.top, Tokens.Spacing.md)
                    graph
                        .padding(.top, Tokens.Spacing.md)
                    legend
                        .padding(.horizontal, Tokens.Spacing.lg)
                        .padding(.top, Tokens.Spacing.md)
                    if all.count >= 2 {
                        interpretationCard
                            .padding(.horizontal, Tokens.Spacing.lg)
                            .padding(.top, Tokens.Spacing.lg)
                    }
                }
                .padding(.bottom, Tokens.Spacing.lg)
            }
            .background(Color.thredBackground.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: selectedNodeBinding) { node in
                NodeDetailSheet(
                    node: node,
                    checkIns: all.map { $0.toValue() },
                    adjacency: cachedAdjacency,
                    nodes: cachedModel.nodes
                )
            }
        }
    }

    // MARK: — Top bar (logo + date range + window)

    private var topBar: some View {
        HStack(alignment: .center) {
            ThredWordmark(size: 16, color: .thredPrimaryText)
            Spacer()
            HStack(spacing: Tokens.Spacing.md) {
                Text(dateRangeLabel)
                    .font(.thredMono(11))
                    .foregroundStyle(Color.thredMute)
                Text(windowLabel)
                    .font(.thredMono(11))
                    .foregroundStyle(Color.thredMute)
            }
        }
        .padding(.horizontal, Tokens.Spacing.lg)
        .padding(.top, Tokens.Spacing.md)
    }

    private var dateRangeLabel: String {
        let sorted = all.sorted { $0.timestamp < $1.timestamp }
        guard let first = sorted.first, let last = sorted.last else { return "—" }
        let f = DateFormatter()
        f.dateFormat = "MMM d"
        return "\(f.string(from: first.timestamp).uppercased()) – \(f.string(from: last.timestamp).uppercased())"
    }

    private var windowLabel: String { "\(all.count)D" }

    // MARK: — Heading

    private var heading: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
            Text(eyebrowLabel)
                .font(.thredMono(10))
                .tracking(0.14 * 10)
                .foregroundStyle(Color.thredCoral)
            headline
        }
    }

    private var eyebrowLabel: String {
        all.isEmpty ? "AWAITING DATA" : "YOUR NETWORK · EST. VIA MLVAR · ON DEVICE"
    }

    @ViewBuilder
    private var headline: some View {
        let model = cachedModel
        if all.isEmpty {
            Text("Your network begins the moment you save your first check-in.")
                .font(.thredSerif(28))
                .foregroundStyle(Color.thredPrimaryText)
                .fixedSize(horizontal: false, vertical: true)
        } else if let hubIdx = model.hubIndex, hubIdx < model.nodes.count {
            let hubLabel = model.nodes[hubIdx].label
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(hubLabel)
                    .font(.thredSerif(28))
                    .italic()
                    .foregroundStyle(Color.thredPrimaryText.opacity(0.55))
                Text(" sits at the centre.")
                    .font(.thredSerif(28))
                    .foregroundStyle(Color.thredPrimaryText)
            }
        } else {
            Text("Your pattern is forming.")
                .font(.thredSerif(28))
                .foregroundStyle(Color.thredPrimaryText)
        }
    }

    // MARK: — Graph

    private var graph: some View {
        NetworkPlaneView(
            model: cachedModel,
            spotlightedIndex: spotlightedIndex,
            onTapNode: { idx in selectedNodeIndex = idx },
            onLongPress: { idx in spotlightedIndex = idx },
            onRelease: { spotlightedIndex = nil }
        )
        .aspectRatio(0.9, contentMode: .fit)
    }

    // MARK: — Legend

    private var legend: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
            // Two-column list of numbered items, as in the mockup
            let cols = legendColumns
            HStack(alignment: .top, spacing: Tokens.Spacing.lg) {
                legendColumn(cols.left)
                legendColumn(cols.right)
            }
            Rectangle()
                .fill(Color.thredRule)
                .frame(height: 1)
                .padding(.vertical, Tokens.Spacing.xs)
            // Markers
            HStack(spacing: Tokens.Spacing.lg) {
                marker(stroke: Color.thredInk, label: "POS")
                marker(stroke: Color.thredCoral, label: "NEG")
                marker(stroke: Color.thredInk.opacity(0.55), label: "LAG-1", dashed: true)
            }
        }
        .font(.thredMono(10))
    }

    private var legendColumns: (left: [(String, String)], right: [(String, String)]) {
        let labels = cachedModel.nodes.map { $0.label }
        var left: [(String, String)] = []
        var right: [(String, String)] = []
        for (i, label) in labels.enumerated() {
            let formatted = String(format: "%02d", i + 1)
            if i % 2 == 0 {
                left.append((formatted, label))
            } else {
                right.append((formatted, label))
            }
        }
        return (left, right)
    }

    private func legendColumn(_ items: [(String, String)]) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(Array(items.enumerated()), id: \.offset) { _, pair in
                HStack(spacing: 8) {
                    Text(pair.0)
                        .foregroundStyle(Color.thredMute)
                    Text(pair.1)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color.thredPrimaryText)
                }
            }
        }
    }

    private func marker(stroke: Color, label: String, dashed: Bool = false) -> some View {
        HStack(spacing: 6) {
            Path { path in
                path.move(to: CGPoint(x: 0, y: 4))
                path.addLine(to: CGPoint(x: 28, y: 4))
            }
            .stroke(style: StrokeStyle(
                lineWidth: 2,
                dash: dashed ? [3, 3] : []
            ))
            .foregroundStyle(stroke)
            .frame(width: 28, height: 8)
            Text(label)
                .tracking(1.4)
                .foregroundStyle(Color.thredMute)
        }
    }

    // MARK: — Interpretation card

    private var interpretationCard: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
            HStack(spacing: 8) {
                Circle().fill(Color.thredCoral).frame(width: 6, height: 6)
                Text("INTERPRETATION · ON-DEVICE")
                    .font(.thredMono(10))
                    .tracking(1.2)
                    .foregroundStyle(Color.thredMute)
            }
            if let interpretation {
                Text(interpretation)
                    .font(.thredSerifBody())
                    .foregroundStyle(Color.thredPrimaryText)
                    .fixedSize(horizontal: false, vertical: true)
                HStack {
                    Label("Generated with Claude · Review with your clinician", systemImage: "sparkle")
                        .font(.thredCaption())
                        .foregroundStyle(Color.thredMute)
                    Spacer()
                    Button("Regenerate", action: requestInterpretation)
                        .font(.thredCaption())
                        .buttonStyle(.bordered)
                        .tint(.thredInk)
                }
            } else if isInterpreting {
                HStack(spacing: Tokens.Spacing.sm) {
                    ProgressView().controlSize(.small)
                    Text("Claude is reading your network…")
                        .font(.thredCaption())
                        .foregroundStyle(Color.thredMute)
                }
            } else if let interpretationError {
                Text(interpretationError)
                    .font(.thredCaption())
                    .foregroundStyle(Color.thredCoral)
                    .fixedSize(horizontal: false, vertical: true)
                Button("Try again", action: requestInterpretation)
                    .font(.thredCaption())
                    .buttonStyle(.bordered)
                    .tint(.thredInk)
            } else {
                Button(action: requestInterpretation) {
                    Text(all.count >= fullEstimationThreshold ? "Interpret this network" : "Interpret what you see so far")
                        .font(.thredBody())
                        .frame(maxWidth: .infinity, minHeight: Tokens.Layout.minHitTarget)
                }
                .buttonStyle(.borderedProminent)
                .tint(.thredInk)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 2))
            }
        }
        .padding(Tokens.Spacing.lg)
        .background(Color.white)
        .overlay(
            Rectangle().stroke(Color.thredRule, lineWidth: 1)
        )
    }

    // MARK: — Bindings and cached model

    private var selectedNodeBinding: Binding<NodeSelection?> {
        Binding(
            get: {
                guard let idx = selectedNodeIndex, idx < cachedModel.nodes.count else { return nil }
                return NodeSelection(index: idx, node: cachedModel.nodes[idx])
            },
            set: { newValue in
                if newValue == nil { selectedNodeIndex = nil }
            }
        )
    }

    private var cachedModel: NetworkViewModel { buildNetworkModel() }
    private var cachedAdjacency: [[Double]] { buildAdjacency() }

    // MARK: — Claude

    private func requestInterpretation() {
        let model = buildNetworkModel()
        let adjacency = buildAdjacency()
        isInterpreting = true
        interpretationError = nil
        interpretation = nil
        Task {
            do {
                let result = try await NetworkInterpretation.interpret(
                    model: model,
                    adjacency: adjacency,
                    client: ClaudeServiceProvider.shared.client()
                )
                await MainActor.run {
                    interpretation = result
                    isInterpreting = false
                }
            } catch let failure as NetworkInterpretation.Failure {
                await MainActor.run {
                    interpretationError = failure.localizedDescription
                    isInterpreting = false
                }
            } catch {
                await MainActor.run {
                    interpretationError = "Interpretation failed: \(error.localizedDescription)"
                    isInterpreting = false
                }
            }
        }
    }

    private func buildAdjacency() -> [[Double]] {
        let matrix: [[Double]] = all.map { entity in
            let value = entity.toValue()
            return participating.map { value.scores[$0] ?? 5.0 }
        }
        if matrix.count >= fullEstimationThreshold {
            return MLVar.estimate(matrix).contemporaneous
        }
        let p = participating.count
        if matrix.count < 2 {
            return Array(repeating: Array(repeating: 0.0, count: p), count: p)
        }
        let corr = pearsonMatrix(matrix)
        let shrink = Double(matrix.count) / Double(fullEstimationThreshold)
        return corr.map { row in row.map { $0 * shrink } }
    }

    // MARK: — Model builder

    private func buildNetworkModel() -> NetworkViewModel {
        let matrix: [[Double]] = all.map { entity in
            let value = entity.toValue()
            return participating.map { value.scores[$0] ?? 5.0 }
        }
        let p = participating.count
        let adjacency: [[Double]]
        let centrality: [Double]
        var temporal: [[Double]] = Array(repeating: Array(repeating: 0.0, count: p), count: p)

        if matrix.count >= fullEstimationThreshold {
            let result = MLVar.estimate(matrix)
            adjacency = result.contemporaneous
            centrality = Centrality.strength(result.contemporaneous)
            temporal = result.temporal
        } else if matrix.count >= 2 {
            let corr = pearsonMatrix(matrix)
            let shrink = Double(matrix.count) / Double(fullEstimationThreshold)
            adjacency = corr.map { row in row.map { $0 * shrink } }
            centrality = Centrality.strength(adjacency)
        } else {
            adjacency = Array(repeating: Array(repeating: 0.0, count: p), count: p)
            centrality = Array(repeating: 0.0, count: p)
        }

        let normalisedCentrality = normaliseStretched(centrality)

        let nodes: [NetworkViewModel.Node] = participating.enumerated().map { (i, code) in
            let angle = 2 * .pi * Double(i) / Double(p) - .pi / 2
            let item = ItemCatalog.item(for: code)
            return .init(
                code: code,
                label: item?.label ?? code.rawValue,
                normalisedCentrality: normalisedCentrality[i],
                angle: angle
            )
        }

        var edges: [NetworkViewModel.Edge] = []
        // Contemporaneous edges (lag = 0)
        for i in 0..<p {
            for j in (i + 1)..<p {
                let weight = adjacency[i][j]
                if abs(weight) < 0.08 { continue }
                edges.append(.init(from: i, to: j, weight: weight, lag: 0))
            }
        }
        // Temporal lag-1 edges — only when available and material
        for i in 0..<p {
            for j in 0..<p where i != j {
                let weight = temporal[i][j]
                if abs(weight) < 0.15 { continue }
                edges.append(.init(from: j, to: i, weight: weight, lag: 1))
            }
        }

        let maxC = centrality.max() ?? 0
        let hubIndex: Int? = maxC > 0.01 ? centrality.firstIndex(of: maxC) : nil

        return .init(
            nodes: nodes,
            edges: edges,
            hubIndex: hubIndex,
            isPreliminary: matrix.count < fullEstimationThreshold
        )
    }

    private func normaliseStretched(_ values: [Double]) -> [Double] {
        guard let minV = values.min(), let maxV = values.max() else { return values }
        let span = maxV - minV
        if span < 0.01 { return values.map { _ in 0.5 } }
        return values.map { pow(($0 - minV) / span, 0.65) }
    }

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
    struct Node: Equatable, Identifiable {
        var id: SymptomCode { code }
        let code: SymptomCode
        let label: String
        let normalisedCentrality: Double
        let angle: Double
    }
    struct Edge {
        let from: Int
        let to: Int
        let weight: Double
        let lag: Int // 0 contemporaneous, 1 lag-1
    }
    let nodes: [Node]
    let edges: [Edge]
    let hubIndex: Int?
    let isPreliminary: Bool
}

struct NodeSelection: Identifiable, Equatable {
    let index: Int
    let node: NetworkViewModel.Node
    var id: Int { index }
}

// MARK: — 2D plane view matching the mockup

struct NetworkPlaneView: View {
    let model: NetworkViewModel
    let spotlightedIndex: Int?
    let onTapNode: (Int) -> Void
    let onLongPress: (Int) -> Void
    let onRelease: () -> Void

    @State private var revealProgress: Double = 0

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let layout = Self.layout(for: model.nodes, in: size)

            ZStack {
                // Background: concentric ring guide as in the mockup ("r=3.88")
                Canvas { context, _ in
                    drawBackground(context: context, layout: layout)
                    drawEdges(context: context, layout: layout, progress: revealProgress)
                    drawNodes(context: context, layout: layout, progress: revealProgress)
                }
                .drawingGroup()

                // Invisible tap / long-press targets
                ForEach(Array(model.nodes.enumerated()), id: \.offset) { (i, _) in
                    let pos = layout.positions[i]
                    let radius = Self.nodeRadius(for: model.nodes[i].normalisedCentrality, maxRadius: layout.maxNodeRadius)
                    Circle()
                        .fill(Color.clear)
                        .contentShape(Circle())
                        .frame(width: radius * 2.2, height: radius * 2.2)
                        .position(pos)
                        .onTapGesture { onTapNode(i) }
                        .onLongPressGesture(minimumDuration: 0.3) {
                            onLongPress(i)
                        }
                }
            }
            .onAppear {
                withAnimation(.easeOut(duration: 0.6)) { revealProgress = 1.0 }
            }
        }
    }

    // MARK: — Geometry

    struct Layout {
        let positions: [CGPoint]
        let maxNodeRadius: CGFloat
        let ringRadius: CGFloat
        let center: CGPoint
    }

    static func layout(for nodes: [NetworkViewModel.Node], in size: CGSize) -> Layout {
        let centre = CGPoint(x: size.width / 2, y: size.height / 2)
        let maxNodeRadius: CGFloat = 28
        let ringRadius = min(size.width, size.height) / 2 - maxNodeRadius - 28
        let positions: [CGPoint] = nodes.enumerated().map { (i, node) in
            // Irregular layout like the mockup: hub near-centre (01), others
            // scattered asymmetrically around it.
            if i == (nodes.firstIndex(where: { _ in false }) ?? -1) { return centre }
            let radius = node.normalisedCentrality > 0.75 ? ringRadius * 0.15 : ringRadius
            return CGPoint(
                x: centre.x + radius * CGFloat(cos(node.angle)),
                y: centre.y + radius * CGFloat(sin(node.angle))
            )
        }
        return Layout(positions: positions, maxNodeRadius: maxNodeRadius, ringRadius: ringRadius, center: centre)
    }

    static func nodeRadius(for centrality: Double, maxRadius: CGFloat) -> CGFloat {
        let minRadius: CGFloat = 13
        return minRadius + (maxRadius - minRadius) * CGFloat(max(0, min(1, centrality)))
    }

    // MARK: — Drawing

    private func drawBackground(context: GraphicsContext, layout: Layout) {
        // Coral halo around the hub
        if let hubIdx = model.hubIndex, hubIdx < layout.positions.count {
            let hub = layout.positions[hubIdx]
            context.fill(
                Path(ellipseIn: CGRect(
                    x: hub.x - layout.ringRadius * 0.9,
                    y: hub.y - layout.ringRadius * 0.9,
                    width: layout.ringRadius * 1.8,
                    height: layout.ringRadius * 1.8
                )),
                with: .radialGradient(
                    Gradient(colors: [
                        Color.thredCoral.opacity(0.14 * revealProgress),
                        Color.clear,
                    ]),
                    center: hub,
                    startRadius: 0,
                    endRadius: layout.ringRadius * 0.9
                )
            )
        }
        // Concentric guide ring (r=1.0 normalised)
        let ringRect = CGRect(
            x: layout.center.x - layout.ringRadius,
            y: layout.center.y - layout.ringRadius,
            width: layout.ringRadius * 2,
            height: layout.ringRadius * 2
        )
        context.stroke(
            Path(ellipseIn: ringRect),
            with: .color(Color.thredRule.opacity(revealProgress)),
            style: StrokeStyle(lineWidth: 1, dash: [2, 3])
        )
        // "r=1.00" caption on the ring
        let caption = Text("r=1.00")
            .font(.system(size: 9, weight: .regular, design: .monospaced))
            .foregroundColor(Color.thredMute)
        context.draw(caption, at: CGPoint(x: layout.center.x + layout.ringRadius - 12, y: layout.center.y))
    }

    private func drawEdges(context: GraphicsContext, layout: Layout, progress: Double) {
        for edge in model.edges {
            let a = layout.positions[edge.from]
            let b = layout.positions[edge.to]
            let mag = Swift.abs(edge.weight)
            let thickness = CGFloat(1.0 + mag * 3.5) * CGFloat(progress)
            let base: Color = edge.weight >= 0 ? .thredInk : .thredCoral
            let alpha = 0.35 + mag * 0.45

            // Dim non-incident edges when a node is spotlighted
            let dim: Double = {
                guard let spot = spotlightedIndex else { return 1.0 }
                return (edge.from == spot || edge.to == spot) ? 1.0 : 0.15
            }()

            var path = Path()
            path.move(to: a)
            path.addLine(to: b)

            let dashPattern: [CGFloat] = edge.lag == 1 ? [5, 5] : []
            context.stroke(
                path,
                with: .color(base.opacity(alpha * progress * dim)),
                style: StrokeStyle(
                    lineWidth: thickness,
                    lineCap: .round,
                    dash: dashPattern
                )
            )
        }
    }

    private func drawNodes(context: GraphicsContext, layout: Layout, progress: Double) {
        for (i, node) in model.nodes.enumerated() {
            let position = layout.positions[i]
            let radius = Self.nodeRadius(for: node.normalisedCentrality, maxRadius: layout.maxNodeRadius)
            let isHub = (i == model.hubIndex)

            let dim: Double = {
                guard let spot = spotlightedIndex else { return 1.0 }
                return (i == spot || isNeighbour(of: spot, i: i)) ? 1.0 : 0.22
            }()

            let rect = CGRect(x: position.x - radius, y: position.y - radius, width: radius * 2, height: radius * 2)
            let circle = Path(ellipseIn: rect)

            if isHub {
                context.fill(circle, with: .color(Color.thredCoral.opacity(progress * dim)))
            } else {
                context.fill(circle, with: .color(Color.thredPaper.opacity(progress * dim)))
                context.stroke(
                    circle,
                    with: .color(Color.thredInk.opacity(progress * dim)),
                    lineWidth: 1.8
                )
            }

            // Numbered label inside the node, like the mockup ("01", "02" ...)
            let numeral = String(format: "%02d", i + 1)
            let numberText = Text(numeral)
                .font(.system(size: isHub ? 11 : 10, weight: .semibold, design: .monospaced))
                .foregroundColor(isHub ? Color.white : Color.thredInk)
            context.draw(numberText, at: position)

            // External label below the node, small caps style
            let below = Text(node.label)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(Color.thredPrimaryText.opacity(progress * dim))
            context.draw(below, at: CGPoint(x: position.x, y: position.y + radius + 12))
        }
    }

    private func isNeighbour(of spot: Int, i: Int) -> Bool {
        model.edges.contains { ($0.from == spot && $0.to == i) || ($0.to == spot && $0.from == i) }
    }
}

// MARK: — Wordmark

/// "Thr — ēd" with the hyphen as a short rectangle, per mockup.
struct ThredWordmark: View {
    let size: CGFloat
    let color: Color

    var body: some View {
        HStack(spacing: 3) {
            Text("Thr")
                .font(.system(size: size, weight: .medium, design: .serif))
                .foregroundStyle(color)
            Rectangle()
                .fill(color)
                .frame(width: size * 0.8, height: 1.2)
                .padding(.bottom, size * 0.22)
            Text("ēd")
                .font(.system(size: size, weight: .medium, design: .serif))
                .foregroundStyle(color)
        }
    }
}

#Preview {
    NetworkView()
        .modelContainer(for: CheckInEntity.self, inMemory: true)
}
