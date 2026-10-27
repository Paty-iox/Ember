import XCTest
@testable import StreakKit

final class CalendarGridTests: XCTestCase {
    private let policy = Fixture.policy

    func testOctober2026StartsOnThursdayWithMondayFirst() {
        let grid = MonthGrid.month(year: 2026, month: 10, policy: policy)
        XCTAssertEqual(grid.dayCount, 31)
        XCTAssertEqual(grid.rows.count, 5)
        XCTAssertEqual(grid.rows[0].prefix(3).compactMap { $0 }.count, 0, "three padding cells before Thursday")
        XCTAssertEqual(grid.rows[0][3], Fixture.day(2026, 10, 1))
        XCTAssertEqual(grid.rows[4][5], Fixture.day(2026, 10, 31))
        XCTAssertNil(grid.rows[4][6])
        XCTAssertEqual(grid.weekdaySymbols.count, 7)
        XCTAssertEqual(grid.weekdaySymbols.first, "M")
    }

    func testFebruary2026FillsFiveRows() {
        let grid = MonthGrid.month(year: 2026, month: 2, policy: policy)
        XCTAssertEqual(grid.dayCount, 28)
        XCTAssertEqual(grid.rows.count, 5)
        XCTAssertEqual(grid.rows[0][6], Fixture.day(2026, 2, 1), "1 Feb 2026 is a Sunday")
    }

    func testShiftingMonthsWrapsYear() {
        let december = MonthGrid.month(year: 2026, month: 12, policy: policy)
        let january = december.shifted(byMonths: 1, policy: policy)
        XCTAssertEqual(january.year, 2027)
        XCTAssertEqual(january.month, 1)
        XCTAssertEqual(january.shifted(byMonths: -1, policy: policy).firstDay, december.firstDay)
    }

    func testHeatmapEndsWithCurrentWeek() {
        let today = Fixture.day(2026, 10, 27)
        let grid = HeatmapGrid.weeks(12, endingOn: today, policy: policy)
        XCTAssertEqual(grid.weeks.count, 12)
        XCTAssertTrue(grid.weeks.allSatisfy { $0.count == 7 })
        XCTAssertEqual(grid.weeks.last?.first, Fixture.day(2026, 10, 26), "last column starts on Monday 26 Oct")
        XCTAssertEqual(grid.weeks.last?.last, Fixture.day(2026, 11, 1))
        XCTAssertEqual(grid.weeks.first?.first, Fixture.day(2026, 8, 10))
        XCTAssertTrue(grid.weeks.last!.contains(today))
    }

    func testHeatmapWithZeroWeeksIsEmpty() {
        XCTAssertTrue(HeatmapGrid.weeks(0, endingOn: Fixture.day(2026, 10, 27), policy: policy).weeks.isEmpty)
    }
}
