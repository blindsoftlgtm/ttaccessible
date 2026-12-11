import XCTest
@testable import ttaccessible

final class FileAttributionTests: XCTestCase {
    func testRemovalNeverBlamesUploader() {
        let actor = FileAttribution.resolve(added: false, username: "uploader", matches: [(12, "Alice")])
        XCTAssertEqual(actor, .removed)
        XCTAssertNil(actor.userID)
        let text = actor.message(file: "test.wav")
        XCTAssertTrue(text.contains("test.wav"))
        XCTAssertFalse(text.contains("Alice"))
        XCTAssertFalse(text.contains("uploader"))
    }

    func testSharedLoginNeverPicksFirstUser() {
        let actor = FileAttribution.resolve(added: true, username: "guest", matches: [(1, "Alfie"), (2, "Bob")])
        XCTAssertEqual(actor, .account("guest"))
        XCTAssertNil(actor.userID)
        XCTAssertTrue(actor.message(file: "song").contains("guest"))
    }

    func testHiddenOrMissingUploader() {
        XCTAssertEqual(FileAttribution.resolve(added: true, username: "user", matches: []), .account("user"))
        XCTAssertEqual(FileAttribution.resolve(added: true, username: "", matches: []), .anonymous)
    }

    func testUniqueUploadUsesSameIdentityForAnnouncementAndHistory() {
        let actor = FileAttribution.resolve(added: true, username: "abc", matches: [(9, "Alice")])
        XCTAssertEqual(actor.userID, 9)
        XCTAssertTrue(actor.message(file: "test.wav").contains("Alice"))
    }
}
