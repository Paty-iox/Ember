import XCTest
@testable import StreakKit

final class StreakCalculatorTests: XCTestCase {
    private let today = Fixture.day(2026, 10, 27)
    private let policy = Fixture.policy

    func testEmptyHistory() {
        let stats = StreakCalculator.stats(completed: [], now: Fixture.moment(2026, 10, 27, 12), policy: policy)
        XCTAssertEqual(stats, StreakStats())
        XCTAssertFalse(stats.isAtRisk)
    }

    func testDoneTodayOnly() {
        let stats = StreakCalculator.stats(completed: [today], now: Fixture.moment(2026, 10, 27, 12), policy: policy)
        XCTAssertEqual(stats.current, 1)
        XCTAssertEqual(stats.longest, 1)
        XCTAssertTrue(stats.isDoneToday)
        XCTAssertFalse(stats.isAtRisk)
        XCTAssertEqual(stats.lastCompleted, today)
    }

    func testRunEndingTodayCountsEveryDay() {
        let completed = Fixture.run(endingOn: today, count: 5)
        XCTAssertEqual(StreakCalculator.currentStreak(completed: completed, today: today, policy: policy), 5)
    }

    func testRunEndingYesterdayIsAliveButAtRisk() {
        let completed = Fixture.run(endingOn: policy.key(today, byAdding: -1), count: 5)
        let stats = StreakCalculator.stats(completed: completed, now: Fixture.moment(2026, 10, 27, 20), policy: policy)
        XCTAssertEqual(stats.current, 5)
        XCTAssertFalse(stats.isDoneToday)
        XCTAssertTrue(stats.isAtRisk)
    }

    func testRunEndingTwoDaysAgoIsBroken() {
        let completed = Fixture.run(endingOn: policy.key(today, byAdding: -2), count: 3)
        let stats = StreakCalculator.stats(completed: completed, now: Fixture.moment(2026, 10, 27, 20), policy: policy)
        XCTAssertEqual(stats.current, 0)
        XCTAssertEqual(stats.longest, 3)
        XCTAssertEqual(stats.totalDays, 3)
    }

    func testLoggingTodayExtendsYesterdaysRun() {
        var completed = Fixture.run(endingOn: policy.key(today, byAdding: -1), count: 6)
        XCTAssertEqual(StreakCalculator.currentStreak(completed: completed, today: today, policy: policy), 6)
        completed.insert(today)
        XCTAssertEqual(StreakCalculator.currentStreak(completed: completed, today: today, policy: policy), 7)
    }

    func testLongestPicksTheLongestOfSeveralRuns() {
        var completed = Fixture.run(endingOn: Fixture.day(2026, 8, 20), count: 9)
        completed.formUnion(Fixture.run(endingOn: Fixture.day(2026, 9, 30), count: 4))
        completed.formUnion(Fixture.run(endingOn: today, count: 2))
        let stats = StreakCalculator.stats(completed: completed, now: Fixture.moment(2026, 10, 27, 9), policy: policy)
        XCTAssertEqual(stats.longest, 9)
        XCTAssertEqual(stats.current, 2)
        XCTAssertEqual(stats.totalDays, 15)
    }

    func testStreakAcrossMonthAndYearBoundaries() {
        let acrossMonth = Fixture.run(endingOn: Fixture.day(2026, 11, 2), count: 5)
        XCTAssertEqual(StreakCalculator.currentStreak(completed: acrossMonth, today: Fixture.day(2026, 11, 2), policy: policy), 5)

        let acrossYear = Fixture.run(endingOn: Fixture.day(2027, 1, 3), count: 10)
        XCTAssertEqual(StreakCalculator.longestStreak(completed: acrossYear, policy: policy), 10)
    }

    func testStreakAcrossDaylightSavingChange() {
        // Sydney moves to AEDT on Sunday 4 October 2026.
        let completed = Fixture.run(endingOn: Fixture.day(2026, 10, 6), count: 5)
        XCTAssertEqual(completed.count, 5)
        XCTAssertTrue(completed.contains(Fixture.day(2026, 10, 2)))
        XCTAssertEqual(StreakCalculator.currentStreak(completed: completed, today: Fixture.day(2026, 10, 6), policy: policy), 5)
        XCTAssertEqual(StreakCalculator.longestStreak(completed: completed, policy: policy), 5)
    }

    func testLateNightPolicyKeepsStreakForEarlyMorningLog() {
        let late = Fixture.lateNightPolicy
        let yesterday = Fixture.day(2026, 10, 26)
        let completed: Set<DayKey> = [yesterday, late.key(for: Fixture.moment(2026, 10, 28, 1, 15))]
        // 1:15am on the 28th counts as the 27th, so the run is the 26th and 27th.
        XCTAssertEqual(StreakCalculator.longestStreak(completed: completed, policy: late), 2)
    }

    func testCompletedCountInWindow() {
        var completed = Fixture.run(endingOn: today, count: 3)
        completed.insert(policy.key(today, byAdding: -10))
        completed.insert(policy.key(today, byAdding: -40))
        XCTAssertEqual(StreakCalculator.completedCount(inLast: 7, completed: completed, today: today, policy: policy), 3)
        XCTAssertEqual(StreakCalculator.completedCount(inLast: 30, completed: completed, today: today, policy: policy), 4)
        XCTAssertEqual(StreakCalculator.completedCount(inLast: 0, completed: completed, today: today, policy: policy), 0)
    }
}
