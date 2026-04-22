import Foundation

public enum SymptomCode: String, Codable, Sendable, CaseIterable, Hashable {
    case mood
    case sleep
    case rumination
    case anxiety
    case energy
    case social
    case appetite
    case concentration
    case irritability
    case worry
    case somaticTension = "somatic_tension"
    case anhedonia
    case phq9q2 = "phq9_q2"
    case phq9q9 = "phq9_q9"
    case gad7q3 = "gad7_q3"
    case gad7q5 = "gad7_q5"
}

public enum ScaleFamily: String, Codable, Sendable, Hashable {
    case phq9
    case gad7
    case custom
}

public enum SymptomDirection: String, Codable, Sendable, Hashable {
    case higherIsWorse = "higher_worse"
    case higherIsBetter = "higher_better"
}

public struct SymptomItem: Codable, Sendable, Hashable {
    public let code: SymptomCode
    public let label: String
    public let scaleFamily: ScaleFamily
    public let direction: SymptomDirection

    public init(code: SymptomCode, label: String, scaleFamily: ScaleFamily, direction: SymptomDirection) {
        self.code = code
        self.label = label
        self.scaleFamily = scaleFamily
        self.direction = direction
    }
}
