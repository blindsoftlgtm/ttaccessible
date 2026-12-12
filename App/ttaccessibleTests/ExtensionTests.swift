import XCTest
@testable import ttaccessible

final class ExtensionTests: XCTestCase {
    func testSDKExample() throws {
        let root = try XCTUnwrap(Bundle(for: Self.self).resourceURL)
        let item = try TTX.parse(Data(contentsOf: root.appendingPathComponent("Moderator.ttx")))
        XCTAssertEqual(item.tools.map { $0.action }, [.accounts, .bans, .properties, .recaps, .intelligence])
    }
    func testSource() throws {
        XCTAssertEqual(try TTX.address("https://github.com/example/tools", source: true).absoluteString, "https://raw.githubusercontent.com/example/tools/HEAD/extensions.json")
        XCTAssertThrowsError(try TTX.address("http://example.com", source: false))
        XCTAssertThrowsError(try TTX.address("https://example.com/a/b", source: true))
        XCTAssertThrowsError(try TTX.catalogue(Data("[]".utf8)))
        let url = try XCTUnwrap(Bundle(for: Self.self).url(forResource: "extensions", withExtension: "json"))
        XCTAssertEqual(try TTX.catalogue(Data(contentsOf: url)).count, 2)
    }
    func testFormat() throws {
        let good = #"{"format":1,"name":"Example","tools":[{"title":"Draft","action":"intelligence","prompt":"Rewrite"}]}"#
        XCTAssertEqual(try TTX.parse(Data(good.utf8)).tools.first?.prompt, "Rewrite")
        for bad in [good.replacingOccurrences(of: "intelligence", with: "exec"),
                    good.replacingOccurrences(of: "Rewrite", with: ""),
                    good.replacingOccurrences(of: "1", with: "2"), String(repeating: " ", count: 65536) + good] {
            XCTAssertThrowsError(try TTX.parse(Data(bad.utf8)))
        }
    }
    func testPermissions() {
        for action in [TTX.Action.accounts, .properties, .bans] {
            let tool = TTX.Tool(title: "Tool", action: action, prompt: nil)
            XCTAssertFalse(tool.allowed(connected: false, admin: true, canBan: true))
            XCTAssertEqual(tool.allowed(connected: true, admin: false, canBan: true), action == .bans)
            XCTAssertEqual(tool.allowed(connected: true, admin: true, canBan: false), action != .bans)
        }
    }
}
