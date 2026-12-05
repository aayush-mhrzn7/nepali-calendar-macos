import Foundation

struct BSDate: Hashable {
    var year: Int
    var month: Int  // 1...12
    var day: Int    // 1...32

    func with(day: Int) -> BSDate { BSDate(year: year, month: month, day: day) }
}

enum BSCalendar {
    /// BS 2000-01-01 is 1943-04-14 (Gregorian).
    private static let epochJDN = jdn(year: 1943, month: 4, day: 14)

    static let monthNames = ["बैशाख", "जेष्ठ", "आषाढ", "श्रावण", "भाद्र", "आश्विन",
                             "कार्तिक", "मंसिर", "पौष", "माघ", "फाल्गुन", "चैत"]
    static let weekdayNames = ["आइत", "सोम", "मंगल", "बुध", "बिहि", "शुक्र", "शनि"]

    static func daysInMonth(year: Int, month: Int) -> Int {
        BSData.monthLengths[year]?[month - 1] ?? 30
    }

    // MARK: Julian day number (pure integer math, no time zones involved)

    private static func jdn(year y: Int, month m: Int, day d: Int) -> Int {
        let a = (14 - m) / 12
        let yy = y + 4800 - a
        let mm = m + 12 * a - 3
        return d + (153 * mm + 2) / 5 + 365 * yy + yy / 4 - yy / 100 + yy / 400 - 32045
    }

    private static func gregorian(fromJDN j: Int) -> (year: Int, month: Int, day: Int) {
        let a = j + 32044
        let b = (4 * a + 3) / 146097
        let c = a - 146097 * b / 4
        let d = (4 * c + 3) / 1461
        let e = c - 1461 * d / 4
        let m = (5 * e + 2) / 153
        return (100 * b + d - 4800 + m / 10, m + 3 - 12 * (m / 10), e - (153 * m + 2) / 5 + 1)
    }

    // MARK: Conversion

    static func toBS(year: Int, month: Int, day: Int) -> BSDate? {
        var remaining = jdn(year: year, month: month, day: day) - epochJDN
        guard remaining >= 0 else { return nil }
        for y in BSData.minYear...BSData.maxYear {
            for m in 1...12 {
                let len = daysInMonth(year: y, month: m)
                if remaining < len { return BSDate(year: y, month: m, day: remaining + 1) }
                remaining -= len
            }
        }
        return nil
    }

    static func toGregorian(_ bs: BSDate) -> (year: Int, month: Int, day: Int) {
        var days = 0
        if bs.year > BSData.minYear {
            for y in BSData.minYear..<bs.year { days += (1...12).reduce(0) { $0 + daysInMonth(year: y, month: $1) } }
        }
        if bs.month > 1 { for m in 1..<bs.month { days += daysInMonth(year: bs.year, month: m) } }
        return gregorian(fromJDN: epochJDN + days + bs.day - 1)
    }

    /// 0 = Sunday ... 6 = Saturday
    static func weekday(of bs: BSDate) -> Int {
        let g = toGregorian(bs)
        return (jdn(year: g.year, month: g.month, day: g.day) + 1) % 7
    }

    static func today() -> BSDate {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Asia/Kathmandu")!
        let c = cal.dateComponents([.year, .month, .day], from: Date())
        return toBS(year: c.year!, month: c.month!, day: c.day!)!
    }

    static func addMonths(_ bs: BSDate, _ delta: Int) -> BSDate {
        var idx = bs.year * 12 + (bs.month - 1) + delta
        idx = max(BSData.minYear * 12, min(BSData.maxYear * 12 + 11, idx))
        return BSDate(year: idx / 12, month: idx % 12 + 1, day: 1)
    }

    // MARK: Formatting

    static func nepaliDigits(_ n: Int) -> String {
        let d = Array("०१२३४५६७८९")
        return String(String(n).compactMap { $0.wholeNumberValue.map { d[$0] } })
    }

    static let gregorianMonthShort = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
}
