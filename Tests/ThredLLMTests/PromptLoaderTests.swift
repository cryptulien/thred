import XCTest
@testable import ThredLLM

final class PromptLoaderTests: XCTestCase {

    func test_allPromptsLoad() throws {
        for name in PromptName.allCases {
            let body = try PromptLoader.load(name)
            XCTAssertFalse(body.isEmpty, "\(name) prompt is empty")
        }
    }

    func test_safetyPromptMentionsFiveLevels() throws {
        let body = try PromptLoader.load(.safetyClassifier)
        XCTAssertTrue(body.contains("none"))
        XCTAssertTrue(body.contains("passive"))
        XCTAssertTrue(body.contains("active_no_plan"))
        XCTAssertTrue(body.contains("active_with_plan"))
        XCTAssertTrue(body.contains("active_with_intent"))
    }

    func test_networkInterpreterForbidsDiagnosisLanguage() throws {
        let body = try PromptLoader.load(.networkInterpreter)
        XCTAssertTrue(body.lowercased().contains("do not diagnose"), "must forbid diagnosis register")
        XCTAssertTrue(body.lowercased().contains("do not recommend interventions"), "must forbid prescriptive advice")
    }
}
