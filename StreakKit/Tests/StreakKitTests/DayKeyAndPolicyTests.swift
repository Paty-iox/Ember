import XCTest
@testable import StreakKit

final class DayKeyAndPolicyTests: XCTestCase {
    func testIntValueRoundTrip() {
        let key = Fixture.day(2026, 10, 27)
        XCTAssertEqual(key.intValue, 20261027)
        XCTAssertEqual(DayKey(intValue: 20261027), key)
        XCTAssertNil(DayKey(intValue: 0))
        XCTAssertNil(DayKey(intValue: 20261327))
    }

    func testOrdering() {
        XCTAssertLessThan(Fixture.day(2026, 10, 27), Fixture.day(2026, 11, 1))
        XCTAssertLessThan(Fixture.day(2025, 12, 31), Fixture.day(2026, 1, 1))
    }

    func testKeyForMomentUsesLocalMidnight() {
        XCTAssertEqual(Fixture.policy.key(for: Fixture.moment(2026, 10, 27, 23, 59)), Fixture.day(2026, 10, 27))
        XCTAssertEqual(Fixture.policy.key(for: Fixture.moment(2026, 10, 28, 0, 0)), Fixture.day(2026, 10, 28))
    }

    func testLateNightPolicyCountsEarlyHoursForPreviousDay() {
        XCTAssertEqual(Fixture.lateNightPolicy.key(for: Fixture.moment(2026, 10, 28, 1, 30)), Fixture.day(2026, 10, 27))
        XCTAssertEqual(Fixture.lateNightPolicy.key(for: Fixture.moment(2026, 10, 28, 3, 0)), Fixture.day(2026, 10, 28))
    }

    func testAddingDaysCrossesMonthAndYear() {
        XCTAssertEqual(Fixture.policy.key(Fixture.day(2026, 10, 31), byAdding: 1), Fixture.day(2026, 11, 1))
        XCTAssertEqual(Fixture.policy.key(Fixture.day(2026, 1, 1), byAdding: -1), Fixture.day(2025, 12, 31))
        XCTAssertEqual(Fixture.policy.key(Fixture.day(2028, 2, 28), byAdding: 1), Fixture.day(2028, 2, 29))
    }

    func testDaysBetween() {
        XCTAssertEqual(Fixture.policy.days(from: Fixture.day(2026, 10, 1), to: Fixture.day(2026, 10, 27)), 26)
        XCTAssertEqual(Fixture.policy.days(from: Fixture.day(2026, 10, 27), to: Fixture.day(2026, 10, 1)), -26)
    }

    func testNextDayStart() {
        let afternoon = Fixture.moment(2026, 10, 27, 15, 0)
        XCTAssertEqual(Fixture.policy.nextDayStart(after: afternoon), Fixture.moment(2026, 10, 28, 0, 0))
        XCTAssertEqual(Fixture.lateNightPolicy.nextDayStart(after: afternoon), Fixture.moment(2026, 10, 28, 3, 0))
    }

    func testWeekdayOffsetWithMondayFirst() {
        XCTAssertEqual(Fixture.policy.weekdayOffset(of: Fixture.day(2026, 10, 26)), 0, "Monday")
        XCTAssertEqual(Fixture.policy.weekdayOffset(of: Fixture.day(2026, 10, 27)), 1, "Tuesday")
        XCTAssertEqual(Fixture.policy.weekdayOffset(of: Fixture.day(2026, 11, 1)), 6, "Sunday")
    }
}
