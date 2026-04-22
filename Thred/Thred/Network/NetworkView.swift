import SwiftUI
import SwiftData
import ThredDesign
import ThredPersistence
import ThredEngine

struct NetworkView: View {
    @Query(sort: \CheckInEntity.timestamp) private var all: [CheckInEntity]

    private let participating: [SymptomCode] = [.mood, .sleep, .anxiety, .rumination, .energy]
    private let fullEstimationThreshold = 10

    @State private var interpretation: String? = nil
    @State private var isInterpreting: Bool = false
    @State private var interpretationError: String? = nil
    @State private var selectedNodeIndex: Int? = nil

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
                        interpretationSection
                        explainer
                    }
                }
                .padding(Tokens.Spacing.lg)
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
        NetworkSceneView(model: cachedModel) { idx in
            selectedNodeIndex = idx
        }
        .aspectRatio(1, contentMode: .fit)
        .background(
            ZStack {
                Color.thredSurface
                RadialGradient(
                    colors: [
                        Color.thredIndigo.opacity(0.10),
                        Color.clear,
                    ],
                    center: .center,
                    startRadius: 20,
                    endRadius: 300
                )
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.card))
        .overlay(alignment: .bottomLeading) {
            HStack(spacing: 6) {
                Image(systemName: "hand.tap")
                Text("Tap for details · Drag to orbit · Pinch to zoom · Long-press to isolate")
            }
            .font(.thredMono(9))
            .tracking(Tokens.Tracking.caption)
            .foregroundStyle(Color.thredMute)
            .padding(Tokens.Spacing.sm)
        }
    }

    // MARK: — Sheet binding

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

    // MARK: — Caches

    private var cachedModel: NetworkViewModel { buildNetworkModel() }
    private var cachedAdjacency: [[Double]] { buildAdjacency() }

    // MARK: — Claude interpretation

    @ViewBuilder
    private var interpretationSection: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
            Text("INTERPRETATION").thredCaptionChrome()
            if let interpretation {
                Text(interpretation)
                    .font(.thredBodyLarge())
                    .foregroundStyle(Color.thredPrimaryText)
                    .fixedSize(horizontal: false, vertical: true)
                Label("Generated with Claude · Review with your clinician", systemImage: "sparkle")
                    .font(.thredCaption())
                    .foregroundStyle(Color.thredMute)
                Button("Regenerate", action: requestInterpretation)
                    .font(.thredCaption())
                    .buttonStyle(.bordered)
                    .tint(.thredInk)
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
                .tint(.thredIndigo)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.card))
            }
        }
    }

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
            return "Tap a node to see its details. Edge thickness grows as correlations emerge across check-ins. The graph sharpens after about ten check-ins, when we estimate the full vector-autoregressive network."
        } else {
            return "Tap a node to see its trend and which symptoms it's most connected to. Node size is the network centrality — larger means more connected. The coral node is the most central symptom. Edge thickness is the partial correlation between two nodes, controlling for the others. Estimated with mlVAR on this device."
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
            let corr = pearsonMatrix(matrix)
            let shrink = Double(matrix.count) / Double(fullEstimationThreshold)
            adjacency = corr.map { row in row.map { $0 * shrink } }
            centrality = Centrality.strength(adjacency)
        } else {
            adjacency = Array(repeating: Array(repeating: 0.0, count: p), count: p)
            centrality = Array(repeating: 0.0, count: p)
        }

        // Stretch min-max so centrality differences are always visible.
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
        for i in 0..<p {
            for j in (i + 1)..<p {
                let weight = adjacency[i][j]
                if abs(weight) < 0.05 { continue }
                edges.append(.init(from: i, to: j, weight: weight))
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
        // Gentle gamma to emphasise spread without exaggerating small variance.
        return values.map { pow(($0 - minV) / span, 0.7) }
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
    struct Edge { let from: Int; let to: Int; let weight: Double }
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

// MARK: — Canvas (3D-styled nodes + tap overlay)

struct NetworkCanvasView: View {
    let model: NetworkViewModel
    let onTapNode: (Int) -> Void

    @State private var revealProgress: Double = 0

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let layout = Self.layout(for: model.nodes, in: size)

            ZStack {
                // Edges + nodes drawn into a single Canvas for performance.
                Canvas { context, _ in
                    Self.drawEdges(context: context, layout: layout, model: model, progress: revealProgress)
                    Self.drawNodes(context: context, layout: layout, model: model, progress: revealProgress)
                }
                .drawingGroup() // rasterise for smoother gradients

                // Invisible tap targets sized + positioned to each node.
                ForEach(Array(model.nodes.enumerated()), id: \.offset) { (i, node) in
                    let position = layout.positions[i]
                    let radius = Self.nodeRadius(for: node.normalisedCentrality, maxRadius: layout.maxNodeRadius)
                    Circle()
                        .fill(Color.clear)
                        .contentShape(Circle())
                        .frame(width: radius * 2.2, height: radius * 2.2)
                        .position(position)
                        .accessibilityLabel("\(node.label) node, tap for details")
                        .accessibilityAddTraits(.isButton)
                        .onTapGesture {
                            onTapNode(i)
                        }
                }
            }
            .onAppear {
                withAnimation(.easeOut(duration: 0.6)) {
                    revealProgress = 1.0
                }
            }
        }
    }

    // MARK: — Layout

    struct Layout {
        let positions: [CGPoint]
        let maxNodeRadius: CGFloat
        let center: CGPoint
    }

    static func layout(for nodes: [NetworkViewModel.Node], in size: CGSize) -> Layout {
        let centre = CGPoint(x: size.width / 2, y: size.height / 2)
        // Leave enough margin for labels below the largest node.
        let maxNodeRadius: CGFloat = 44
        let circleRadius = min(size.width, size.height) / 2 - maxNodeRadius - 30
        let positions: [CGPoint] = nodes.map { node in
            CGPoint(
                x: centre.x + circleRadius * CGFloat(cos(node.angle)),
                y: centre.y + circleRadius * CGFloat(sin(node.angle))
            )
        }
        return Layout(positions: positions, maxNodeRadius: maxNodeRadius, center: centre)
    }

    static func nodeRadius(for centrality: Double, maxRadius: CGFloat) -> CGFloat {
        let minRadius: CGFloat = 22
        return minRadius + (maxRadius - minRadius) * CGFloat(max(0, min(1, centrality)))
    }

    // MARK: — Drawing

    static func drawEdges(context: GraphicsContext, layout: Layout, model: NetworkViewModel, progress: Double) {
        for edge in model.edges {
            let a = layout.positions[edge.from]
            let b = layout.positions[edge.to]
            let abs = Swift.abs(edge.weight)
            let thickness = CGFloat(Tokens.Network.edgeMinWidth
                + (Tokens.Network.edgeMaxWidth - Tokens.Network.edgeMinWidth) * abs) * CGFloat(progress)
            let opacity = (Tokens.Network.edgeOpacityMin
                + (Tokens.Network.edgeOpacityMax - Tokens.Network.edgeOpacityMin) * abs) * progress

            var path = Path()
            path.move(to: a)
            path.addLine(to: b)

            let edgeColor = edge.weight >= 0
                ? Color.thredInk
                : Color.thredCoral
            context.stroke(
                path,
                with: .color(edgeColor.opacity(opacity)),
                style: StrokeStyle(lineWidth: thickness, lineCap: .round)
            )
        }
    }

    static func drawNodes(context: GraphicsContext, layout: Layout, model: NetworkViewModel, progress: Double) {
        for (i, node) in model.nodes.enumerated() {
            let position = layout.positions[i]
            let r = nodeRadius(for: node.normalisedCentrality, maxRadius: layout.maxNodeRadius)
            let isHub = (i == model.hubIndex)

            // 1) Soft drop shadow below the sphere.
            let shadowRect = CGRect(
                x: position.x - r * 0.8,
                y: position.y + r * 0.6,
                width: r * 1.6,
                height: r * 0.35
            )
            let shadowPath = Path(ellipseIn: shadowRect)
            context.fill(
                shadowPath,
                with: .color(Color.black.opacity(0.15 * progress))
            )

            // 2) Outer glow so the sphere reads as lit, not flat.
            let glowRect = CGRect(x: position.x - r * 1.4, y: position.y - r * 1.4, width: r * 2.8, height: r * 2.8)
            context.fill(
                Path(ellipseIn: glowRect),
                with: .radialGradient(
                    Gradient(colors: [
                        (isHub ? Color.thredCoral : Color.thredIndigo).opacity(0.18 * progress),
                        .clear,
                    ]),
                    center: position,
                    startRadius: r,
                    endRadius: r * 1.4
                )
            )

            // 3) The sphere itself — radial gradient with highlight top-left.
            let sphereRect = CGRect(x: position.x - r, y: position.y - r, width: r * 2, height: r * 2)
            let spherePath = Path(ellipseIn: sphereRect)
            let gradient = Gradient(stops: sphereGradientStops(isHub: isHub))
            context.fill(
                spherePath,
                with: .radialGradient(
                    gradient,
                    center: CGPoint(x: position.x - r * 0.35, y: position.y - r * 0.45),
                    startRadius: 0,
                    endRadius: r * 1.3
                )
            )

            // 4) Thin rim to anchor the edge of the sphere visually.
            context.stroke(
                spherePath,
                with: .color((isHub ? Color.thredCoral : Color.thredInk).opacity(0.35 * progress)),
                lineWidth: 1
            )

            // 5) Top highlight crescent for the glossy 3D read.
            let highlightRect = CGRect(
                x: position.x - r * 0.5,
                y: position.y - r * 0.75,
                width: r * 0.9,
                height: r * 0.3
            )
            context.fill(
                Path(ellipseIn: highlightRect),
                with: .color(Color.white.opacity(0.25 * progress))
            )

            // 6) Label, always BELOW the sphere with a small gap.
            let label = Text(node.label)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Color.thredPrimaryText)
            context.draw(label, at: CGPoint(x: position.x, y: position.y + r + 14))
        }
    }

    /// Gradient stops for a soft convex sphere.
    /// The hub uses coral with a warm highlight; peripherals use indigo.
    static func sphereGradientStops(isHub: Bool) -> [Gradient.Stop] {
        if isHub {
            return [
                .init(color: Color(red: 1.00, green: 0.75, blue: 0.65), location: 0.00),
                .init(color: Color(red: 0.92, green: 0.48, blue: 0.28), location: 0.55),
                .init(color: Color(red: 0.72, green: 0.30, blue: 0.15), location: 1.00),
            ]
        } else {
            return [
                .init(color: Color(red: 0.56, green: 0.58, blue: 0.92), location: 0.00),
                .init(color: Color(red: 0.27, green: 0.29, blue: 0.75), location: 0.55),
                .init(color: Color(red: 0.14, green: 0.16, blue: 0.48), location: 1.00),
            ]
        }
    }
}

// MARK: — Legacy helpers kept for the PDF renderer elsewhere

extension NetworkCanvasView {
    /// Legacy initialiser used by previews; the real view takes an onTap callback.
    init(model: NetworkViewModel) {
        self.init(model: model, onTapNode: { _ in })
    }
}

#Preview {
    NetworkView()
        .modelContainer(for: CheckInEntity.self, inMemory: true)
}
