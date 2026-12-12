import XCTest
@testable import ttaccessible

final class ExtensionTests: XCTestCase {
    func testSource() throws {
        let api = try TTX.address("https://github.com/example/tools", source: true)
        XCTAssertEqual(api.absoluteString, "https://api.github.com/repos/example/tools/releases")
        XCTAssertThrowsError(try TTX.address("http://example.com", source: false))
        XCTAssertThrowsError(try TTX.address("https://example.com/a/b", source: true))
        XCTAssertThrowsError(try TTX.address("https://raw.githubusercontent.com/example/tools/main/file.ttx", source: false))
        XCTAssertTrue(TTX.assets([], api: api).isEmpty)
    }

    func testReleaseSelection() throws {
        let api = try TTX.address("https://github.com/example/tools", source: true)
        let file = #"{"tag_name":"v1","draft":false,"prerelease":false,"assets":[{"name":"file.ttx","state":"uploaded","size":100,"browser_download_url":"https://github.com/example/tools/releases/download/v1/file.ttx"}]}"#
        let cases = [file, file.replacingOccurrences(of: "draft\":false", with: "draft\":true"),
                     file.replacingOccurrences(of: "prerelease\":false", with: "prerelease\":true"),
                     file.replacingOccurrences(of: ".ttx", with: ".zip"),
                     file.replacingOccurrences(of: "example/tools", with: "another/tools"),
                     file.replacingOccurrences(of: "uploaded", with: "starter"),
                     file.replacingOccurrences(of: "100", with: "70000")]
        let data = Data(("[" + cases.joined(separator: ",") + "]").utf8)
        let releases = try JSONDecoder().decode([TTX.Release].self, from: data)
        XCTAssertEqual(TTX.assets(releases, api: api).map(\.name), ["file.ttx — v1"])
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
