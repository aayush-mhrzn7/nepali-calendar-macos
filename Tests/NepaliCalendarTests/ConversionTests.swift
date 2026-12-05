import XCTest
@testable import NepaliCalendar

final class ConversionTests: XCTestCase {
    func testKnownDates() {
        // From the reference UI: Chaitra 1, 2082 = 15 Mar 2026; Chaitra 21 = 4 Apr 2026
        XCTAssertEqual(BSCalendar.toBS(year: 2026, month: 3, day: 15), BSDate(year: 2082, month: 12, day: 1))
        XCTAssertEqual(BSCalendar.toBS(year: 2026, month: 4, day: 4), BSDate(year: 2082, month: 12, day: 21))
        XCTAssertEqual(BSCalendar.toBS(year: 2025, month: 4, day: 14), BSDate(year: 2082, month: 1, day: 1))
    }
    func testRoundTrip() {
        for y in [2000, 2050, 2082, 2089] {
            for m in 1...12 {
                for d in [1, BSCalendar.daysInMonth(year: y, month: m)] {
                    let bs = BSDate(year: y, month: m, day: d)
                    let g = BSCalendar.toGregorian(bs)
                    XCTAssertEqual(BSCalendar.toBS(year: g.year, month: g.month, day: g.day), bs)
                }
            }
        }
    }
    func testWeekday() {
        XCTAssertEqual(BSCalendar.weekday(of: BSDate(year: 2082, month: 12, day: 1)), 0) // Sunday
        XCTAssertEqual(BSCalendar.weekday(of: BSDate(year: 2082, month: 12, day: 7)), 6) // Saturday
    }
}
