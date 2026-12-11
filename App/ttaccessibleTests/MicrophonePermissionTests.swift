import AVFoundation
import XCTest
@testable import ttaccessible

@MainActor
final class MicrophonePermissionTests: XCTestCase {
    func testExistingDecisionNeverRequestsAccessAndReflectsRevocation() {
        let gate = MicrophonePermission()
        var results: [Bool] = []
        for status in [AVAuthorizationStatus.authorized, .denied, .restricted, .authorized] {
            gate.check(status: status, request: { _ in XCTFail("Unexpected permission request") }) {
                results.append($0)
            }
        }
        XCTAssertEqual(results, [true, false, false, true])
    }

    func testOverlappingRequestsUseOnePrompt() {
        let gate = MicrophonePermission()
        var finish: ((Bool) -> Void)?
        var results: [Bool] = []
        var prompts = 0
        for _ in 0..<2 {
            gate.check(status: .notDetermined, request: { prompts += 1; finish = $0 }) {
                results.append($0)
            }
        }
        XCTAssertEqual(prompts, 1)
        XCTAssertTrue(results.isEmpty)
        finish?(true)
        XCTAssertEqual(results, [true, true])
        gate.check(status: .notDetermined, request: { $0(false) }) { results.append($0) }
        XCTAssertEqual(results, [true, true, false])
    }
}
