import XCTest
@testable import NOCTA

final class CoreModelTests: XCTestCase {
    func testDemoLibraryContainsTracks() {
        XCTAssertGreaterThanOrEqual(DemoTrack.library.count, 3)
    }

    func testTrackLyricsHaveOrderedTimestamps() {
        for track in DemoTrack.library {
            XCTAssertFalse(track.lyrics.isEmpty)
            for line in track.lyrics {
                XCTAssertLessThanOrEqual(line.startTime, line.endTime)
                for word in line.words {
                    XCTAssertLessThanOrEqual(word.startTime, word.endTime)
                }
            }
        }
    }

    func testLyricsWordsAreChronological() {
        for track in DemoTrack.library {
            let words = track.lyrics.flatMap(\.words)
            for pair in zip(words, words.dropFirst()) {
                XCTAssertLessThanOrEqual(pair.0.startTime, pair.1.startTime)
            }
        }
    }
}
