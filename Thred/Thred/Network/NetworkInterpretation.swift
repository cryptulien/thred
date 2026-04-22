import Foundation
import ThredEngine
import ThredLLM
import ThredPersistence

/// Serialises the network snapshot into the shape the `NetworkInterpreter`
/// prompt expects, invokes Claude, and returns the interpretation sentence.
enum NetworkInterpretation {

    struct Payload: Encodable {
        struct NodeJSON: Encodable { let code: String; let label: String }
        struct EdgeJSON: Encodable { let from: String; let to: String; let weight: Double; let lag: Int }
        let nodes: [NodeJSON]
        let edges: [EdgeJSON]
        let centrality: [String: Double]
        let bridges: [String]
    }

    struct Response: Decodable { let interpretation: String }

    enum Failure: Error, LocalizedError {
        case missingAPIKey
        case encoding
        case api(Error)
        case parsing(String)

        var errorDescription: String? {
            switch self {
            case .missingAPIKey:
                return "Set your Claude API key in Settings to get an interpretation."
            case .encoding:
                return "Could not encode the network for interpretation."
            case .api(let inner):
                return "Claude call failed: \(inner.localizedDescription)"
            case .parsing(let raw):
                return "Claude returned unexpected output: \(raw.prefix(120))"
            }
        }
    }

    static func interpret(
        model: NetworkViewModel,
        adjacency: [[Double]],
        client: ClaudeClient?
    ) async throws -> String {
        guard let client else { throw Failure.missingAPIKey }

        let nodeList = model.nodes.map { Payload.NodeJSON(code: $0.code.rawValue, label: $0.label) }
        let edgeList = model.edges.map { edge in
            Payload.EdgeJSON(
                from: model.nodes[edge.from].code.rawValue,
                to: model.nodes[edge.to].code.rawValue,
                weight: round(edge.weight * 1000) / 1000,
                lag: 0
            )
        }
        let centrality = Dictionary(uniqueKeysWithValues: model.nodes.map {
            ($0.code.rawValue, round($0.normalisedCentrality * 1000) / 1000)
        })
        let bridgeCodes: [String] = model.hubIndex.map { [model.nodes[$0].code.rawValue] } ?? []

        let payload = Payload(nodes: nodeList, edges: edgeList, centrality: centrality, bridges: bridgeCodes)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        guard let data = try? encoder.encode(payload),
              let userText = String(data: data, encoding: .utf8) else {
            throw Failure.encoding
        }

        let prompt: String
        do {
            prompt = try PromptLoader.load(.networkInterpreter)
        } catch {
            throw Failure.encoding
        }

        let raw: String
        do {
            raw = try await client.generate(prompt: prompt, userText: userText)
        } catch {
            throw Failure.api(error)
        }

        // Claude is instructed to return `{"interpretation": "..."}`. Parse liberally:
        // strip markdown fences if present, then decode.
        let trimmed = Self.stripFences(raw)
        if let interpretation = try? JSONDecoder().decode(Response.self, from: Data(trimmed.utf8)) {
            return interpretation.interpretation
        }
        // Tolerate the model sending raw sentences — acceptable for MVP.
        if !trimmed.isEmpty { return trimmed }
        throw Failure.parsing(raw)
    }

    /// Strips leading/trailing whitespace and any ```json … ``` fences.
    private static func stripFences(_ text: String) -> String {
        var t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if t.hasPrefix("```") {
            if let firstNewline = t.firstIndex(of: "\n") {
                t = String(t[t.index(after: firstNewline)...])
            }
            if t.hasSuffix("```") {
                t = String(t.dropLast(3))
            }
        }
        return t.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
