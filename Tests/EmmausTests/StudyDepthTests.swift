import XCTest
@testable import Emmaus

final class StudyDepthTests: XCTestCase {

    // MARK: Hebrew parsing

    func testHebrewVerbDecodes() throws {
        let plain = try XCTUnwrap(Morphology.hebrew("Vqp3ms"))
        XCTAssertTrue(plain.contains("qal"))
        XCTAssertTrue(plain.contains("perfect"))
        XCTAssertTrue(plain.contains("3rd person"))
        XCTAssertTrue(plain.contains("masculine"))
        XCTAssertTrue(plain.contains("singular"))
    }

    func testHebrewNounDecodes() throws {
        let plain = try XCTUnwrap(Morphology.hebrew("Ncfsa"))
        XCTAssertTrue(plain.contains("noun"))
        XCTAssertTrue(plain.contains("common"))
        XCTAssertTrue(plain.contains("feminine"))
        XCTAssertTrue(plain.contains("singular"))
        XCTAssertTrue(plain.contains("absolute"))
    }

    func testHebrewPrefixesAreNamed() throws {
        let plain = try XCTUnwrap(Morphology.hebrew("HVqp3ms"))
        XCTAssertTrue(plain.contains("verb"))
        XCTAssertTrue(plain.contains("qal"))
        XCTAssertEqual(Morphology.hebrew("HC"), "conjunction")
        XCTAssertEqual(Morphology.hebrew("HTd"), "article")
    }

    // MARK: Greek parsing

    func testGreekVerbUsesTheLibraryExpansion() throws {
        let store = BibleStore(db: try openLibraryDatabase())
        let plain = try XCTUnwrap(Morphology.plainEnglish("V-IAI-3S", bible: store))
        XCTAssertTrue(plain.contains("imperfect"))
        XCTAssertTrue(plain.contains("active"))
        XCTAssertTrue(plain.contains("indicative"))
        XCTAssertTrue(plain.contains("3rd person"))
    }

    func testCompoundGreekCodesAreJoined() throws {
        let store = BibleStore(db: try openLibraryDatabase())
        let plain = try XCTUnwrap(Morphology.plainEnglish("T-GSM;N-GSM", bible: store))
        XCTAssertTrue(plain.contains("genitive"))
        XCTAssertTrue(plain.contains("·"))
    }

    func testFilterPattern() {
        let none = Morphology.GreekFilter()
        XCTAssertEqual(none.sqlPattern(), "V-___%")
        let aoristPassiveParticiple = Morphology.GreekFilter(tense: "A", voice: "P", mood: "P")
        XCTAssertEqual(aoristPassiveParticiple.sqlPattern(), "V-APP%")
        XCTAssertTrue(none.isEmpty)
    }

    func testMorphologySearchReturnsOccurrences() throws {
        let store = BibleStore(db: try openLibraryDatabase())
        let results = store.morphologicalOccurrences(pattern: "V-APP%", book: nil, limit: 20)
        XCTAssertFalse(results.isEmpty)
        XCTAssertTrue(results.allSatisfy { $0.morph.hasPrefix("V-APP") })
    }

    // MARK: Adaptive plans

    func testGeneratedPlanCoversEveryChapterOnce() {
        let books = DemoBooks.all
        let definition = PlanLibrary.Definition(id: "custom", name: "Your plan",
                                                subtitle: "NT in 90 days", days: 90, bookRange: 40...66)
        let plan = PlanLibrary.plan(for: definition, books: books)
        XCTAssertEqual(plan.days.count, 90)
        let chapters = plan.days.flatMap { $0.readings }
        let expected = books.filter { (40...66).contains($0.id) }.reduce(0) { $0 + max(1, $1.chapters) }
        XCTAssertEqual(chapters.count, expected)
        XCTAssertEqual(Set(chapters.map { "\($0.book):\($0.chapter)" }).count, expected)
        XCTAssertTrue(plan.days.allSatisfy { !$0.readings.isEmpty })
    }

    // MARK: One search box

    func testCommentarySearchFindsItsQuery() throws {
        let store = BibleStore(db: try openLibraryDatabase())
        let hits = store.searchCommentary("love", limit: 5)
        XCTAssertFalse(hits.isEmpty)
        XCTAssertTrue(hits.allSatisfy { $0.body.localizedCaseInsensitiveContains("love") })
        XCTAssertFalse(hits.first?.work.isEmpty ?? true)
    }

    func testCommentarySearchIgnoresWhitespace() throws {
        let store = BibleStore(db: try openLibraryDatabase())
        XCTAssertTrue(store.searchCommentary("   ").isEmpty)
    }
}
