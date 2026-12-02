import XCTest
@testable import Emmaus

final class HandoutTests: XCTestCase {
    private let day = Date(timeIntervalSince1970: 1_796_083_200) // 2026-11-30 UTC

    func testIncludesTextCreditAndDate() {
        let md = Handout.chapter(
            reference: "John 1",
            translationName: "King James Version",
            credit: "Public domain.",
            verses: [(1, "In the beginning was the Word."), (2, "The same was in the beginning.")],
            notes: [:],
            exportedOn: day
        )
        XCTAssertTrue(md.hasPrefix("# John 1"))
        XCTAssertTrue(md.contains("**1** In the beginning was the Word."))
        XCTAssertTrue(md.contains("Scripture: Public domain."))
        XCTAssertFalse(md.contains("## Notes"))
        XCTAssertTrue(md.hasSuffix("Prepared with Emmaus on 2026-11-30."))
    }

    func testNotesAreListedInVerseOrderWithLineBreaksFlattened() {
        let md = Handout.chapter(
            reference: "John 1",
            translationName: "KJV",
            credit: "",
            verses: [(1, "a"), (2, "b"), (3, "c")],
            notes: [3: "Third\nline", 1: "First"],
            exportedOn: day
        )
        guard let first = md.range(of: "- **1** First"),
              let third = md.range(of: "- **3** Third line") else {
            return XCTFail("notes missing from handout")
        }
        XCTAssertLessThan(first.lowerBound, third.lowerBound)
        XCTAssertFalse(md.contains("Scripture:"))
    }
}
