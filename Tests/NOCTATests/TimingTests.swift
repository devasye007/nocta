import XCTest
@testable import NOCTA

final class TimingTests: XCTestCase {
    func testLyricsfileUsesRealWordTimes() {
        let flat = "version: '1.0'\nmetadata:\n  title: Test\nlines:\n- text: 'It''s a beautiful day'\n  start_ms: 1000\n  end_ms: 4000\n  words:\n  - text: 'It''s '\n    start_ms: 1000\n  - text: 'a '\n    start_ms: 1500\n  - text: beau\n    start_ms: 1700\n  - text: 'tiful '\n    start_ms: 2100\n  - text: day\n    start_ms: 3000\nplain: |\n  text: no\n"
        let lines = Lyricsfile.parse(flat)
        XCTAssertEqual(lines.count, 1)
        XCTAssertEqual(lines[0].words.map(\.text), ["It's", "a", "beautiful", "day"])
        XCTAssertEqual(lines[0].words.map(\.startTime), [1.0, 1.5, 1.7, 3.0])
        XCTAssertEqual(lines[0].exact, true)
    }

    func testLyricsfileWithWordsBeforeTimes() {
        let nested = "lines:\n  - text: One two\n    words:\n      - text: \"One \"\n        start_ms: 290\n      - text: \"two\"\n        start_ms: 536\n    start_ms: 290\n    end_ms: 900\n"
        let lines = Lyricsfile.parse(nested)
        XCTAssertEqual(lines.first?.words.map(\.startTime), [0.29, 0.536])
        XCTAssertEqual(lines.first?.endTime, 0.9)
    }

    func testWordsKnowTheirActs() {
        XCTAssertEqual(WordAct.of("Broken,"), .shatter)
        XCTAssertEqual(WordAct.of("breaking"), .shatter)
        XCTAssertEqual(WordAct.of("downhill"), .down)
        XCTAssertEqual(WordAct.of("runnin'"), .rush)
        XCTAssertNil(WordAct.of("the"))
    }
}
