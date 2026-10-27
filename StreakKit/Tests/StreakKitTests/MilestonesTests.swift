import XCTest
@testable import StreakKit

final class MilestonesTests: XCTestCase {
    func testKnownMilestones() {
        XCTAssertTrue(Milestones.isMilestone(3))
        XCTAssertTrue(Milestones.isMilestone(7))
        XCTAssertTrue(Milestones.isMilestone(365))
        XCTAssertFalse(Milestones.isMilestone(1))
        XCTAssertFalse(Milestones.isMilestone(8))
        XCTAssertFalse(Milestones.isMilestone(0))
    }

    func testEveryYearAfterAThousand() {
        XCTAssertTrue(Milestones.isMilestone(1095))
        XCTAssertFalse(Milestones.isMilestone(1100))
    }

    func testNextMilestone() {
        XCTAssertEqual(Milestones.next(after: 0), 3)
        XCTAssertEqual(Milestones.next(after: 7), 14)
        XCTAssertEqual(Milestones.next(after: 13), 14)
        XCTAssertEqual(Milestones.next(after: 1000), 1095)
        XCTAssertEqual(Milestones.next(after: 1095), 1460)
    }

    func testTitles() {
        XCTAssertEqual(Milestones.title(for: 7), "One week!")
        XCTAssertEqual(Milestones.title(for: 30), "One month!")
        XCTAssertEqual(Milestones.title(for: 150), "150 days!")
    }
}
