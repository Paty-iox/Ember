import XCTest
@testable import StreakKit

/// Fixture weeks run Monday to Sunday. In October 2026 the Mondays are the 5th, 12th, 19th and 26th.
final class StreakFreezeTests: XCTestCase {
    private let policy = Fixture.policy
    private let today = Fixture.day(2026, 10, 27)          // Tuesday
    private let noon = Fixture.moment(2026, 10, 27, 12)

    private func days(_ list: Int...) -> Set<DayKey> {
        Set(list.map { Fixture.day(2026, 10, $0) })
    }

    private func stats(_ completed: Set<DayKey>, freeze: FreezePolicy = .onePerWeek) -> StreakStats {
        StreakCalculator.stats(completed: completed, now: noon, policy: policy, freeze: freeze)
    }

    func testOneMissInAWeekIsFrozenAndTheStreakCarriesOn() {
        let completed = days(21, 22, 24, 25, 26, 27)       // Friday the 23rd missed
        let frozen = stats(completed)
        XCTAssertEqual(frozen.frozenDays, days(23))
        XCTAssertEqual(frozen.current, 6, "frozen days bridge the gap but are not counted")
        XCTAssertEqual(frozen.longest, 6)

        let unfrozen = stats(completed, freeze: .none)
        XCTAssertEqual(unfrozen.current, 4)
        XCTAssertTrue(unfrozen.frozenDays.isEmpty)
    }

    func testSecondMissInTheSameWeekBreaksTheStreak() {
        let result = stats(days(19, 20, 22, 24, 25, 26, 27))   // Wednesday 21st and Friday 23rd missed
        XCTAssertEqual(result.frozenDays, days(21), "only the first miss of the week is covered")
        XCTAssertEqual(result.current, 4)
        XCTAssertEqual(result.longest, 4)
    }

    func testANewWeekBringsANewFreeze() {
        let result = stats(days(23, 24, 27))                   // Sunday 25th and Monday 26th missed
        XCTAssertEqual(result.frozenDays, days(25, 26))
        XCTAssertEqual(result.current, 3)
        XCTAssertEqual(result.freezesLeftThisWeek, 0)
    }

    func testYesterdayFrozenLeavesTodayAtRisk() {
        let result = stats(days(23, 24, 25))                   // Monday 26th missed, today open
        XCTAssertEqual(result.frozenDays, days(26))
        XCTAssertEqual(result.current, 3)
        XCTAssertFalse(result.isDoneToday)
        XCTAssertEqual(result.freezesLeftThisWeek, 0)
        XCTAssertTrue(result.isAtRisk)
        XCTAssertFalse(result.isProtected)
    }

    func testUnusedFreezeProtectsAnOpenToday() {
        let result = stats(days(24, 25, 26))                   // nothing missed, today open
        XCTAssertEqual(result.current, 3)
        XCTAssertTrue(result.frozenDays.isEmpty)
        XCTAssertEqual(result.freezesLeftThisWeek, 1)
        XCTAssertTrue(result.isProtected)
        XCTAssertFalse(result.isAtRisk)
    }

    func testDoneTodayIsNeitherProtectedNorAtRisk() {
        let result = stats(days(25, 26, 27))
        XCTAssertTrue(result.isDoneToday)
        XCTAssertFalse(result.isProtected)
        XCTAssertFalse(result.isAtRisk)
        XCTAssertEqual(result.freezesLeftThisWeek, 1)
    }

    func testNoFreezeIsSpentOnceTheStreakIsGone() {
        let result = stats(days(10))                           // one Saturday, then nothing
        XCTAssertEqual(result.frozenDays, days(11, 12), "Sunday and the new week's Monday, then it breaks")
        XCTAssertEqual(result.current, 0)
        XCTAssertEqual(result.longest, 1)
        XCTAssertEqual(result.freezesLeftThisWeek, 1, "later weeks keep their freeze")
    }

    func testLoggingAFrozenDayHandsTheFreezeBack() {
        var completed = days(19, 20, 22, 24, 25, 26, 27)
        XCTAssertEqual(stats(completed).current, 4)
        completed.insert(Fixture.day(2026, 10, 21))            // backfill the first miss
        let result = stats(completed)
        XCTAssertEqual(result.frozenDays, days(23), "the freeze now covers the other miss")
        XCTAssertEqual(result.current, 8)
    }

    func testTwoPerWeekCoversTwoMissesInARow() {
        let result = stats(days(19, 20, 21, 24, 25, 26, 27), freeze: .twoPerWeek)   // Thursday 22nd and Friday 23rd missed
        XCTAssertEqual(result.frozenDays, days(22, 23))
        XCTAssertEqual(result.current, 7, "frozen days bridge the gap but are not counted")
        XCTAssertEqual(result.freezesLeftThisWeek, 2, "a new week started on Monday the 26th")
    }

    func testTwoPerWeekBreaksOnTheThirdMiss() {
        let result = stats(days(19, 20, 24, 25, 26, 27), freeze: .twoPerWeek)       // 21st, 22nd and 23rd missed
        XCTAssertEqual(result.frozenDays, days(21, 22))
        XCTAssertEqual(result.current, 4)
        XCTAssertEqual(result.longest, 4)
    }

    func testTwoPerWeekCountsDownThroughTheWeek() {
        let fresh = stats(days(24, 25, 26), freeze: .twoPerWeek)                    // today open, nothing missed
        XCTAssertEqual(fresh.freezesLeftThisWeek, 2)
        XCTAssertTrue(fresh.isProtected)

        let oneUsed = stats(days(23, 24, 25), freeze: .twoPerWeek)                  // Monday 26th missed, today open
        XCTAssertEqual(oneUsed.frozenDays, days(26))
        XCTAssertEqual(oneUsed.freezesLeftThisWeek, 1)
        XCTAssertTrue(oneUsed.isProtected, "the second freeze still covers today")
        XCTAssertFalse(oneUsed.isAtRisk)
    }

    func testFreezeBudgetCanBeLarger() {
        let result = stats(days(19, 20, 22, 24, 25, 26, 27), freeze: FreezePolicy(perWeek: 2))
        XCTAssertEqual(result.frozenDays, days(21, 23))
        XCTAssertEqual(result.current, 7)
    }

    func testFreezeAcrossDaylightSavingChange() {
        // Sydney moves to AEDT on Sunday 4 October 2026.
        let completed = days(1, 2, 3, 5, 6)
        let result = StreakCalculator.stats(completed: completed, now: Fixture.moment(2026, 10, 6, 12), policy: policy, freeze: .onePerWeek)
        XCTAssertEqual(result.frozenDays, days(4))
        XCTAssertEqual(result.current, 5)
    }

    func testEmptyHistoryWithFreezes() {
        let result = stats([])
        XCTAssertEqual(result.current, 0)
        XCTAssertTrue(result.frozenDays.isEmpty)
        XCTAssertEqual(result.freezesLeftThisWeek, 1)
        XCTAssertFalse(result.isProtected)
    }

    func testDaysAfterTodayAreIgnoredUntilTheyArrive() {
        let result = stats(days(26, 28))                       // the 28th is tomorrow
        XCTAssertEqual(result.current, 1)
        XCTAssertFalse(result.isDoneToday)
        XCTAssertEqual(result.totalDays, 2)
    }

    func testHelpersAcceptAFreezePolicy() {
        let completed = days(21, 22, 24, 25, 26, 27)
        XCTAssertEqual(StreakCalculator.currentStreak(completed: completed, today: today, policy: policy, freeze: .onePerWeek), 6)
        XCTAssertEqual(StreakCalculator.longestStreak(completed: completed, policy: policy, freeze: .onePerWeek), 6)
        XCTAssertEqual(StreakCalculator.longestStreak(completed: completed, policy: policy), 4)
    }

    func testWeekStart() {
        XCTAssertEqual(policy.weekStart(of: today), Fixture.day(2026, 10, 26))
        XCTAssertEqual(policy.weekStart(of: Fixture.day(2026, 10, 25)), Fixture.day(2026, 10, 19))
        XCTAssertEqual(policy.weekStart(of: Fixture.day(2026, 10, 26)), Fixture.day(2026, 10, 26))
    }
}
