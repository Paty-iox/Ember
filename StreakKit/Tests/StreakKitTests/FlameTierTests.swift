import XCTest
@testable import StreakKit

final class FlameTierTests: XCTestCase {
    func testTierBoundaries() {
        XCTAssertEqual(FlameTier(streak: -1), .none)
        XCTAssertEqual(FlameTier(streak: 0), .none)
        XCTAssertEqual(FlameTier(streak: 1), .spark)
        XCTAssertEqual(FlameTier(streak: 2), .spark)
        XCTAssertEqual(FlameTier(streak: 3), .ember)
        XCTAssertEqual(FlameTier(streak: 6), .ember)
        XCTAssertEqual(FlameTier(streak: 7), .flame)
        XCTAssertEqual(FlameTier(streak: 29), .flame)
        XCTAssertEqual(FlameTier(streak: 30), .blaze)
        XCTAssertEqual(FlameTier(streak: 99), .blaze)
        XCTAssertEqual(FlameTier(streak: 100), .inferno)
        XCTAssertEqual(FlameTier(streak: 5000), .inferno)
    }

    func testEachTierStartsAtItsThreshold() {
        for tier in FlameTier.allCases {
            XCTAssertEqual(FlameTier(streak: tier.threshold), tier)
            if tier.threshold > 0 {
                XCTAssertLessThan(FlameTier(streak: tier.threshold - 1), tier)
            }
        }
    }

    func testGrowthLandsOnMilestoneDays() {
        for tier in FlameTier.allCases where tier >= .ember {
            XCTAssertTrue(Milestones.isMilestone(tier.threshold), "\(tier) should begin on a celebrated day")
        }
    }

    func testTiersAreOrdered() {
        XCTAssertEqual(FlameTier.allCases.sorted(), FlameTier.allCases)
        XCTAssertTrue(FlameTier.blaze > .flame)
    }
}
