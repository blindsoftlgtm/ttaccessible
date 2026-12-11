import XCTest
@testable import ttaccessible

@MainActor
final class MicrophoneArrayTests: XCTestCase {
    private let array = AudioDevicePreference(persistentID: AudioDevicePreference.arrayUID, displayName: "Built-in")
    private let usb = AudioDevicePreference(persistentID: "usb", displayName: "USB")

    func testPreviousInputSurvivesRestart() throws {
        for original in [usb, .systemDefault] {
            var prefs = AppPreferences()
            prefs.selectInput(original)
            prefs.selectInput(array)
            prefs.selectInput(array)
            let data = try JSONEncoder().encode(prefs)
            var restored = try JSONDecoder().decode(AppPreferences.self, from: data)
            XCTAssertEqual(restored.preferredInputDevice, array)
            XCTAssertEqual(restored.inputBeforeArray, original)
            let previous = try XCTUnwrap(restored.inputBeforeArray)
            restored.selectInput(previous)
            XCTAssertEqual(restored.preferredInputDevice, original)
            XCTAssertNil(restored.inputBeforeArray)
        }
    }

    func testManualSelectionReplacesReturnDevice() throws {
        var prefs = AppPreferences()
        prefs.selectInput(array)
        prefs.selectInput(usb)
        XCTAssertNil(prefs.inputBeforeArray)
        prefs.selectInput(array)
        XCTAssertEqual(prefs.inputBeforeArray, usb)
    }
}
