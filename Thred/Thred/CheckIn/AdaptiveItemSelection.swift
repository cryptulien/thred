import Foundation
import ThredLLM
import ThredPersistence

/// Picks the seven items Thrēd asks at the next check-in.
/// Calls Claude with the `AdaptiveItemSelector` prompt if the user has an API
/// key configured; otherwise returns the deterministic default rotation.
///
/// Always includes `mood` and `sleep` — the load-bearing items for the network.
enum AdaptiveItemSelection {

    static let minimumItems = 7
    static let alwaysIncluded: [SymptomCode] = [.mood, .sleep]

    struct Response: Decodable { let items: [String] }

    /// Returns seven item codes. Falls back to `ItemCatalog.defaultRotation`
    /// on any failure (missing key, malformed response, offline).
    static func select(
        from recentCheckIns: [CheckIn],
        client: ClaudeClient?
    ) async -> [SymptomCode] {
        let defaults = fillTo(seven: ItemCatalog.defaultRotation)

        guard let client else { return defaults }

        // Build the sanitised payload: last 3 days of scores in a flat array.
        let cutoff = Date().addingTimeInterval(-3 * 86_400)
        let recent = recentCheckIns
            .filter { $0.timestamp >= cutoff }
            .sorted { $0.timestamp < $1.timestamp }
        let payload: [String: Any] = [
            "history": recent.map { c -> [String: Any] in
                [
                    "timestamp": ISO8601DateFormatter().string(from: c.timestamp),
                    "scores": Dictionary(uniqueKeysWithValues: c.scores.map { ($0.key.rawValue, $0.value) }),
                ]
            },
            "always_include": alwaysIncluded.map { $0.rawValue },
            "vocabulary": ItemCatalog.all.map { $0.code.rawValue },
            "target_count": minimumItems,
        ]
        guard let data = try? JSONSerialization.data(withJSONObject: payload),
              let userText = String(data: data, encoding: .utf8) else {
            return defaults
        }

        let prompt: String
        do {
            prompt = try PromptLoader.load(.adaptiveItemSelector)
        } catch {
            return defaults
        }

        do {
            let raw = try await client.generate(prompt: prompt, userText: userText)
            let cleaned = stripFences(raw)
            guard let responseData = cleaned.data(using: .utf8),
                  let response = try? JSONDecoder().decode(Response.self, from: responseData) else {
                return defaults
            }
            let parsed = response.items.compactMap(SymptomCode.init(rawValue:))
            // Ensure mood + sleep are present; backfill from defaults if missing.
            var unique = Array(Set(parsed))
            for must in alwaysIncluded where !unique.contains(must) {
                unique.append(must)
            }
            if unique.count < minimumItems {
                for extra in ItemCatalog.defaultRotation where !unique.contains(extra) {
                    unique.append(extra)
                    if unique.count == minimumItems { break }
                }
            }
            if unique.count >= minimumItems {
                // Preserve the model's chosen order when possible, truncated to 7.
                var ordered: [SymptomCode] = []
                for code in alwaysIncluded where unique.contains(code) {
                    ordered.append(code)
                }
                for code in parsed where !ordered.contains(code) && unique.contains(code) {
                    ordered.append(code)
                    if ordered.count == minimumItems { break }
                }
                if ordered.count < minimumItems {
                    for code in unique where !ordered.contains(code) {
                        ordered.append(code)
                        if ordered.count == minimumItems { break }
                    }
                }
                return Array(ordered.prefix(minimumItems))
            }
            return defaults
        } catch {
            return defaults
        }
    }

    private static func fillTo(seven codes: [SymptomCode]) -> [SymptomCode] {
        var out = codes
        for code in ItemCatalog.all.map(\.code) where out.count < minimumItems && !out.contains(code) {
            out.append(code)
        }
        return Array(out.prefix(minimumItems))
    }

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
