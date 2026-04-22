import SwiftUI
import SceneKit
import ThredDesign
import ThredPersistence

/// Real 3D rendering of the network using SceneKit. SCNSpheres with Phong
/// shading, a directional key light + ambient fill, and deterministic circular
/// layout on the XY plane. Embedded in SwiftUI via `UIViewRepresentable`.
///
/// Interactivity:
/// - Two-finger pan / pinch → camera orbit and zoom (SceneKit's built-in
///   allowsCameraControl).
/// - Single-tap → calls `onTapNode(i)` so the SwiftUI layer opens the detail
///   sheet.
/// - Long-press (≥ 0.35 s) → dims non-selected nodes and non-incident edges,
///   releases on touch up.
struct NetworkSceneView: UIViewRepresentable {
    let model: NetworkViewModel
    let onTapNode: (Int) -> Void

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView(frame: .zero, options: [
            SCNView.Option.preferredRenderingAPI.rawValue: NSNumber(value: SCNRenderingAPI.metal.rawValue)
        ])
        view.scene = buildScene()
        view.allowsCameraControl = true
        view.defaultCameraController.interactionMode = .orbitCenteredArcball
        view.defaultCameraController.inertiaEnabled = true
        view.antialiasingMode = .multisampling4X
        view.autoenablesDefaultLighting = false
        view.backgroundColor = .clear
        view.isOpaque = false

        context.coordinator.view = view
        context.coordinator.model = model

        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        let longPress = UILongPressGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleLongPress(_:)))
        longPress.minimumPressDuration = 0.35
        view.addGestureRecognizer(tap)
        view.addGestureRecognizer(longPress)

        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        context.coordinator.model = model
        // Rebuild when the model changes materially (data added, centrality updated).
        uiView.scene = buildScene()
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(onTapNode: onTapNode)
    }

    // MARK: — Scene construction

    private func buildScene() -> SCNScene {
        let scene = SCNScene()
        scene.background.contents = UIColor.clear

        // Camera
        let camera = SCNCamera()
        camera.zNear = 0.1
        camera.zFar = 200
        camera.fieldOfView = 46
        let cameraNode = SCNNode()
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 0, 30)
        cameraNode.name = "camera"
        scene.rootNode.addChildNode(cameraNode)

        // Key light (slightly warm, top-left)
        let keyLight = SCNLight()
        keyLight.type = .directional
        keyLight.intensity = 1200
        keyLight.color = UIColor(red: 1.0, green: 0.95, blue: 0.88, alpha: 1)
        let keyLightNode = SCNNode()
        keyLightNode.light = keyLight
        keyLightNode.eulerAngles = SCNVector3(-Float.pi / 4, -Float.pi / 4, 0)
        scene.rootNode.addChildNode(keyLightNode)

        // Ambient fill (cool, balances the key)
        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.intensity = 350
        ambient.color = UIColor(red: 0.70, green: 0.72, blue: 0.90, alpha: 1)
        let ambientNode = SCNNode()
        ambientNode.light = ambient
        scene.rootNode.addChildNode(ambientNode)

        // Rim light (cold, opposite side) for silhouette
        let rim = SCNLight()
        rim.type = .directional
        rim.intensity = 400
        rim.color = UIColor(red: 0.50, green: 0.55, blue: 1.0, alpha: 1)
        let rimNode = SCNNode()
        rimNode.light = rim
        rimNode.eulerAngles = SCNVector3(0, Float.pi, 0)
        scene.rootNode.addChildNode(rimNode)

        // Layout: circular on XY plane, node radius ∝ centrality
        let circleRadius: Float = 9
        let nodeCount = model.nodes.count
        var nodePositions: [SCNVector3] = []

        for (i, node) in model.nodes.enumerated() {
            let angle = Float(node.angle) // already set as -π/2 + 2πi/n
            let pos = SCNVector3(
                circleRadius * cos(angle),
                -circleRadius * sin(angle),
                0
            )
            nodePositions.append(pos)

            let isHub = (i == model.hubIndex)
            let sphereRadius: Float = Float(1.4 + node.normalisedCentrality * 1.4)
            let sphere = SCNSphere(radius: CGFloat(sphereRadius))
            sphere.segmentCount = 48

            let material = SCNMaterial()
            material.lightingModel = .physicallyBased
            material.diffuse.contents = isHub
                ? UIColor(red: 0.86, green: 0.36, blue: 0.19, alpha: 1)
                : UIColor(red: 0.28, green: 0.30, blue: 0.78, alpha: 1)
            material.metalness.contents = 0.15
            material.roughness.contents = 0.42
            material.specular.contents = UIColor.white.withAlphaComponent(0.45)
            material.emission.contents = isHub
                ? UIColor(red: 0.20, green: 0.05, blue: 0.02, alpha: 1)
                : UIColor(red: 0.04, green: 0.05, blue: 0.14, alpha: 1)
            sphere.firstMaterial = material

            let sphereNode = SCNNode(geometry: sphere)
            sphereNode.position = pos
            sphereNode.name = "node-\(i)"
            sphereNode.categoryBitMask = 1 << 0
            scene.rootNode.addChildNode(sphereNode)

            // Floating label plane
            let plane = SCNPlane(width: 5.5, height: 1.4)
            plane.cornerRadius = 0.1
            let textImage = labelImage(node.label)
            let labelMat = SCNMaterial()
            labelMat.diffuse.contents = textImage
            labelMat.isDoubleSided = true
            labelMat.lightingModel = .constant
            labelMat.writesToDepthBuffer = false
            plane.firstMaterial = labelMat
            let labelNode = SCNNode(geometry: plane)
            labelNode.position = SCNVector3(pos.x, pos.y - sphereRadius - 1.4, pos.z + 0.1)
            labelNode.constraints = [SCNBillboardConstraint()]
            labelNode.name = "label-\(i)"
            scene.rootNode.addChildNode(labelNode)
        }

        // Edges — SCNCylinder stretched between nodes
        for edge in model.edges {
            let a = nodePositions[edge.from]
            let b = nodePositions[edge.to]
            let edgeNode = cylinderBetween(from: a, to: b, weight: edge.weight)
            edgeNode.name = "edge-\(edge.from)-\(edge.to)"
            scene.rootNode.addChildNode(edgeNode)
        }

        // Gentle initial spin, settles quickly — conforms to design-system §7
        // "no post-settle jiggle" because we stop at 0.6s.
        let spin = SCNAction.rotateBy(x: 0, y: 0.3, z: 0, duration: 1.0)
        let settle = SCNAction.rotateBy(x: 0, y: -0.15, z: 0, duration: 0.6)
        scene.rootNode.runAction(SCNAction.sequence([spin, settle]))

        return scene
    }

    private func cylinderBetween(from a: SCNVector3, to b: SCNVector3, weight: Double) -> SCNNode {
        let dx = b.x - a.x, dy = b.y - a.y, dz = b.z - a.z
        let distance = sqrt(dx * dx + dy * dy + dz * dz)
        let thickness = Float(0.06 + min(0.42, Swift.abs(weight) * 0.5))

        let cyl = SCNCylinder(radius: CGFloat(thickness), height: CGFloat(distance))
        let mat = SCNMaterial()
        mat.lightingModel = .constant
        mat.diffuse.contents = (weight >= 0)
            ? UIColor(red: 0.10, green: 0.12, blue: 0.25, alpha: 0.55 + Swift.abs(weight) * 0.25)
            : UIColor(red: 0.86, green: 0.36, blue: 0.19, alpha: 0.55 + Swift.abs(weight) * 0.25)
        mat.writesToDepthBuffer = false
        cyl.firstMaterial = mat

        let node = SCNNode(geometry: cyl)
        node.position = SCNVector3((a.x + b.x) / 2, (a.y + b.y) / 2, (a.z + b.z) / 2)

        // Align the cylinder (default Y-axis) with the vector ab.
        let up = SCNVector3(0, 1, 0)
        let ab = SCNVector3(dx, dy, dz)
        let abNorm = normalize(ab)
        let rotationAxis = cross(up, abNorm)
        let dot = up.x * abNorm.x + up.y * abNorm.y + up.z * abNorm.z
        let angle = acos(max(-1, min(1, dot)))
        if length(rotationAxis) > 0.0001 {
            node.rotation = SCNVector4(rotationAxis.x, rotationAxis.y, rotationAxis.z, angle)
        }
        return node
    }

    // MARK: — Label rendering (rasterised glyph)

    private func labelImage(_ text: String) -> UIImage {
        let size = CGSize(width: 440, height: 112)
        UIGraphicsBeginImageContextWithOptions(size, false, 3)
        defer { UIGraphicsEndImageContext() }
        guard let ctx = UIGraphicsGetCurrentContext() else { return UIImage() }
        ctx.setFillColor(UIColor.clear.cgColor)
        ctx.fill(CGRect(origin: .zero, size: size))
        let attr: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 48, weight: .medium),
            .foregroundColor: UIColor(red: 14/255, green: 16/255, blue: 32/255, alpha: 1),
            .paragraphStyle: {
                let p = NSMutableParagraphStyle()
                p.alignment = .center
                return p
            }()
        ]
        let textSize = (text as NSString).size(withAttributes: attr)
        let rect = CGRect(
            x: (size.width - textSize.width) / 2,
            y: (size.height - textSize.height) / 2,
            width: textSize.width,
            height: textSize.height
        )
        (text as NSString).draw(in: rect, withAttributes: attr)
        return UIGraphicsGetImageFromCurrentImageContext() ?? UIImage()
    }

    // MARK: — Coordinator

    final class Coordinator: NSObject {
        weak var view: SCNView?
        var model: NetworkViewModel?
        let onTapNode: (Int) -> Void

        init(onTapNode: @escaping (Int) -> Void) {
            self.onTapNode = onTapNode
        }

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let view, let model else { return }
            let location = gesture.location(in: view)
            let hits = view.hitTest(location, options: [
                SCNHitTestOption.boundingBoxOnly: NSNumber(value: true),
                SCNHitTestOption.ignoreChildNodes: NSNumber(value: false),
            ])
            for hit in hits {
                if let name = hit.node.name, let idx = Self.nodeIndex(from: name), idx < model.nodes.count {
                    onTapNode(idx)
                    return
                }
            }
        }

        @objc func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
            guard let view, let model else { return }
            switch gesture.state {
            case .began:
                let location = gesture.location(in: view)
                let hits = view.hitTest(location, options: nil)
                for hit in hits {
                    if let name = hit.node.name, let idx = Self.nodeIndex(from: name), idx < model.nodes.count {
                        spotlight(idx: idx, on: view, model: model)
                        return
                    }
                }
            case .ended, .cancelled, .failed:
                resetSpotlight(on: view)
            default:
                break
            }
        }

        private func spotlight(idx: Int, on view: SCNView, model: NetworkViewModel) {
            let neighbourIndices: Set<Int> = Set(
                model.edges
                    .filter { $0.from == idx || $0.to == idx }
                    .flatMap { [$0.from, $0.to] }
            )
            for (i, _) in model.nodes.enumerated() {
                guard let sphere = view.scene?.rootNode.childNode(withName: "node-\(i)", recursively: false) else { continue }
                sphere.opacity = (i == idx || neighbourIndices.contains(i)) ? 1.0 : 0.25
                if let label = view.scene?.rootNode.childNode(withName: "label-\(i)", recursively: false) {
                    label.opacity = sphere.opacity
                }
            }
            for edge in model.edges {
                guard let e = view.scene?.rootNode.childNode(withName: "edge-\(edge.from)-\(edge.to)", recursively: false) else { continue }
                e.opacity = (edge.from == idx || edge.to == idx) ? 1.0 : 0.1
            }
        }

        private func resetSpotlight(on view: SCNView) {
            guard let root = view.scene?.rootNode else { return }
            for child in root.childNodes {
                if child.name?.starts(with: "node-") == true || child.name?.starts(with: "label-") == true || child.name?.starts(with: "edge-") == true {
                    child.opacity = 1.0
                }
            }
        }

        private static func nodeIndex(from name: String) -> Int? {
            guard let dash = name.firstIndex(of: "-") else { return nil }
            let tail = name[name.index(after: dash)...]
            if name.starts(with: "node-") {
                return Int(tail)
            }
            if name.starts(with: "label-") {
                return Int(tail)
            }
            return nil
        }
    }
}

// MARK: — Tiny vector maths

private func cross(_ a: SCNVector3, _ b: SCNVector3) -> SCNVector3 {
    SCNVector3(
        a.y * b.z - a.z * b.y,
        a.z * b.x - a.x * b.z,
        a.x * b.y - a.y * b.x
    )
}

private func length(_ v: SCNVector3) -> Float {
    sqrt(v.x * v.x + v.y * v.y + v.z * v.z)
}

private func normalize(_ v: SCNVector3) -> SCNVector3 {
    let l = length(v)
    return l == 0 ? v : SCNVector3(v.x / l, v.y / l, v.z / l)
}
