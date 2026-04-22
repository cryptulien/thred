//
//  ContentView.swift
//  Thred
//
//  Created by Julien Lelandais on 22/04/2026.
//

import SwiftUI
import ThredEngine
import ThredFixtures
import ThredPersistence

struct ContentView: View {
    var body: some View {
        VStack(spacing: 12) {
            Text("Thrēd")
                .font(.system(size: 28, weight: .medium))
            Text(integrationStatus)
                .font(.system(.caption, design: .monospaced))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }

    private var integrationStatus: String {
        do {
            let seed = try DemoSeed.load()
            let symptoms: [SymptomCode] = [.mood, .sleep, .rumination, .anxiety, .energy, .social]
            let matrix = seed.sorted { $0.timestamp < $1.timestamp }.map { check in
                symptoms.map { check.scores[$0] ?? 5.0 }
            }
            let result = MLVar.estimate(matrix)
            let strength = Centrality.strength(result.contemporaneous)
            let hub = strength.indices.max(by: { strength[$0] < strength[$1] })!
            return "smoke test OK — \(seed.count) check-ins, hub: \(symptoms[hub].rawValue)"
        } catch {
            return "smoke test FAIL: \(error)"
        }
    }
}

#Preview {
    ContentView()
}
