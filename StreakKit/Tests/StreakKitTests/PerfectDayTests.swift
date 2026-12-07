import XCTest
@testable import StreakKit

/// Fixture weeks run Monday to Sunday. In October 2026 the Mondays are the 5th, 12th, 19th and 26th.
final class PerfectDayTests: XCTestCase {
    private let policy = Fixture.policy
    private let noon = Fixture.moment(2026, 10, 27, 12)    // Tuesday

    private func days(_ list: Int...) -> Set<DayKey> {
        Set(list.map { Fixture.day(2026, 10, $0) })
    }

    private func habit(_ completed: Set<DayKey>, from start: Int = 1) -> HabitHistory {
        HabitHistory(completed: completed, startDay: Fixture.day(2026, 10, start))
    }

    private func stats(_ habits: [HabitHistory], freeze: FreezePolicy = .onePerWeek) -> DayStats {
        PerfectDayCalculator.stats(habits: habits, now: noon, policy: policy, freeze: freeze)
    }

    func testNoHabitsMeansNothingToShow() {
        let result = stats([])
        XCTAssertEqual(result, DayStats())
        XCTAssertFalse(result.isAllDoneToday)
    }

    func testEverythingDoneEveryDayCountsEachDay() {
        let result = stats([habit(days(25, 26, 27), from: 25), habit(days(25, 26, 27), from: 25)])
        XCTAssertEqual(result.total, 2)
        XCTAssertEqual(result.doneToday, 2)
        XCTAssertTrue(result.isAllDoneToday)
        XCTAssertEqual(result.perfectStreak, 3)
    }

    func testAnOpenTodayDoesNotBreakTheRun() {
        let result = stats([habit(days(25, 26, 27), from: 25), habit(days(25, 26), from: 25)])
        XCTAssertEqual(result.doneToday, 1)
        XCTAssertFalse(result.isAllDoneToday)
        XCTAssertEqual(result.perfectStreak, 2, "today is not over, so the run stands at yesterday")
    }

    func testAMissWithNoFreezeEndsTheRun() {
        let habits = [habit(days(23, 24, 25, 26, 27), from: 23), habit(days(23, 24, 26, 27), from: 23)]
        XCTAssertEqual(stats(habits, freeze: .none).perfectStreak, 2)
    }

    func testAMissCoveredByAFreezeStillCounts() {
        // Second habit misses Sunday the 25th. Its freeze covers it and the other habit was done.
        let habits = [habit(days(23, 24, 25, 26, 27), from: 23), habit(days(23, 24, 26, 27), from: 23)]
        XCTAssertEqual(stats(habits).perfectStreak, 5)
    }

    func testADayWithEveryHabitFrozenIsBridgedButNotCounted() {
        let habits = [habit(days(23, 24, 26, 27), from: 23), habit(days(23, 24, 26, 27), from: 23)]
        XCTAssertEqual(stats(habits).perfectStreak, 4)
    }

    func testASecondMissInTheWeekEndsTheRun() {
        // Second habit misses Wednesday the 21st (frozen) and Friday the 23rd (not covered).
        let first = habit(days(19, 20, 21, 22, 23, 24, 25, 26, 27), from: 19)
        let second = habit(days(19, 20, 22, 24, 25, 26, 27), from: 19)
        XCTAssertEqual(stats([first, second]).perfectStreak, 4)
    }

    func testAHabitAddedLaterDoesNotReachBack() {
        let old = habit(days(21, 22, 23, 24, 25, 26, 27), from: 21)
        let new = habit(days(26, 27), from: 26)
        XCTAssertEqual(stats([old, new]).perfectStreak, 7)
    }

    func testANewHabitLeftUndoneOnItsFirstDayEndsTheRun() {
        // Added on the 25th but first logged on the 26th. Nothing to freeze, so the 25th is a miss.
        let old = habit(days(21, 22, 23, 24, 25, 26, 27), from: 21)
        let new = habit(days(26, 27), from: 25)
        XCTAssertEqual(stats([old, new]).perfectStreak, 2)
    }

    func testAHabitLoggedBeforeItsStartDayCountsFromThatLog() {
        // Backfilled the day before it was created.
        let old = habit(days(24, 25, 26, 27), from: 24)
        let new = habit(days(25, 26, 27), from: 26)
        XCTAssertEqual(stats([old, new]).perfectStreak, 4)
    }

    func testAHabitNeverLoggedHoldsTodayOpenAndEndsTheRunAtItsStart() {
        let old = habit(days(24, 25, 26, 27), from: 24)
        let untouched = habit([], from: 26)
        let result = stats([old, untouched])
        XCTAssertEqual(result.doneToday, 1)
        XCTAssertEqual(result.total, 2)
        XCTAssertEqual(result.perfectStreak, 0)
    }

    func testOneHabitMatchesItsOwnStreak() {
        let completed = days(21, 22, 24, 25, 26, 27)       // Friday the 23rd frozen
        let own = StreakCalculator.stats(completed: completed, now: noon, policy: policy, freeze: .onePerWeek)
        XCTAssertEqual(stats([habit(completed, from: 21)]).perfectStreak, own.current)
    }
}
