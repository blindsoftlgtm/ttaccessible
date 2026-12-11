import XCTest
@testable import ttaccessible

final class HeadTrackingTests: XCTestCase {
    func testHeadTurnsAndManualPan() {
        XCTAssertEqual(VoicePosition.lateral(seat: 0, pan: 0, yaw: .pi / 2), 1, accuracy: 0.001)
        XCTAssertEqual(VoicePosition.lateral(seat: 0, pan: 0, yaw: -.pi / 2), -1, accuracy: 0.001)
        XCTAssertEqual(VoicePosition.lateral(seat: 0.7, pan: -1, yaw: .pi / 2), 0, accuracy: 0.001)
        XCTAssertEqual(VoicePosition.lateral(seat: 0.4, pan: 0, yaw: -0.4), 0, accuracy: 0.001)
    }

    func testStaleAndClearedMotionFallsBack() {
        let pose = HeadPose()
        XCTAssertNil(pose.yaw(at: 0))
        pose.publish(0.3, at: 1)
        XCTAssertEqual(pose.yaw(at: 1.1), 0.3)
        XCTAssertNil(pose.yaw(at: 1.5))
        pose.publish(nil, at: 2)
        XCTAssertNil(pose.yaw(at: 2))
    }

    func testFarEarDelayedAndQuieter() {
        for side: Float in [-1, 1] {
            var renderer = VoicePosition(rate: 48000)
            let samples = (0..<40).map { renderer.render($0 == 0 ? 1 : 0, side: side) }
            let near = samples.map { side > 0 ? $0.1 : $0.0 }
            let far = samples.map { side > 0 ? $0.0 : $0.1 }
            XCTAssertEqual(near[0], 1)
            XCTAssertEqual(far.firstIndex(where: { $0 > 0 }), 30)
            XCTAssertEqual(far.reduce(0, +), 0.4, accuracy: 0.001)
        }
    }

    func testCentredVoicePreservesBothEars() {
        var renderer = VoicePosition(rate: 44100)
        for i in 0..<100 {
            let pair = renderer.render(Float(i), side: 0)
            XCTAssertEqual(pair.0, Float(i))
            XCTAssertEqual(pair.1, Float(i))
        }
    }
}
