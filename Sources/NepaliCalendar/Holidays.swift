import Foundation

/// A holiday on one of three kinds of dates:
///  - `bs`:   same Bikram Sambat month/day every year, e.g. "01-01" (Nepali New Year)
///  - `ad`:   same Gregorian month/day every year, e.g. "12-25" (Christmas)
///  - `date`: one specific Gregorian date, e.g. "2025-10-02" (lunar festivals)
/// International holidays are drawn in orange; Nepali ones in red.
struct Holiday: Codable {
    let name: String
    var bs: String? = nil
    var ad: String? = nil
    var date: String? = nil
    var international: Bool? = nil

    var isInternational: Bool { international ?? false }
}

/// Bundled holidays plus optional extras from
/// ~/Library/Application Support/NepaliCalendar/holidays.json (an array of `Holiday`).
final class HolidayStore {
    static let shared = HolidayStore()
    private var cache: [Int: [BSDate: [Holiday]]] = [:]

    func holidays(on date: BSDate) -> [Holiday] { map(forYear: date.year)[date] ?? [] }

    private func map(forYear year: Int) -> [BSDate: [Holiday]] {
        if let m = cache[year] { return m }
        var m: [BSDate: [Holiday]] = [:]
        func add(_ bs: BSDate?, _ h: Holiday) {
            if let bs, bs.year == year { m[bs, default: []].append(h) }
        }
        for h in bundled + userHolidays() {
            if let p = ints(h.bs), p.count == 2 { add(BSDate(year: year, month: p[0], day: p[1]), h) }
            // A BS year spans two Gregorian years (BS - 57 and BS - 56).
            if let p = ints(h.ad), p.count == 2 {
                for gy in [year - 57, year - 56] { add(BSCalendar.toBS(year: gy, month: p[0], day: p[1]), h) }
            }
            if let p = ints(h.date), p.count == 3 { add(BSCalendar.toBS(year: p[0], month: p[1], day: p[2]), h) }
        }
        cache[year] = m
        return m
    }

    private func ints(_ s: String?) -> [Int]? { s?.split(separator: "-").compactMap { Int($0) } }

    private func userHolidays() -> [Holiday] {
        let url = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("NepaliCalendar/holidays.json")
        guard let data = try? Data(contentsOf: url) else { return [] }
        return (try? JSONDecoder().decode([Holiday].self, from: data)) ?? []
    }

    private let bundled: [Holiday] = [
        // Fixed Bikram Sambat dates (every year)
        Holiday(name: "नयाँ वर्ष", bs: "01-01"),
        Holiday(name: "लोकतन्त्र दिवस", bs: "01-11"),
        Holiday(name: "गणतन्त्र दिवस", bs: "02-15"),
        Holiday(name: "संविधान दिवस", bs: "06-03"),
        Holiday(name: "तमु ल्होसार", bs: "09-15"),
        Holiday(name: "पृथ्वी जयन्ती", bs: "09-27"),
        Holiday(name: "माघे संक्रान्ति", bs: "10-01"),
        Holiday(name: "शहीद दिवस", bs: "10-16"),
        Holiday(name: "प्रजातन्त्र दिवस", bs: "11-07"),

        // International, fixed Gregorian dates (every year)
        Holiday(name: "New Year's Day", ad: "01-01", international: true),
        Holiday(name: "Valentine's Day", ad: "02-14", international: true),
        Holiday(name: "Women's Day", ad: "03-08", international: true),
        Holiday(name: "Labour Day", ad: "05-01", international: true),
        Holiday(name: "Halloween", ad: "10-31", international: true),
        Holiday(name: "Christmas", ad: "12-25", international: true),
        Holiday(name: "New Year's Eve", ad: "12-31", international: true),

        // Lunar / religious holidays, BS 2082 only. Verify against the official calendar.
        Holiday(name: "बुद्ध जयन्ती", date: "2025-05-12"),
        Holiday(name: "इद उल अज्हा", date: "2025-06-07"),
        Holiday(name: "जनै पूर्णिमा", date: "2025-08-09"),
        Holiday(name: "कृष्ण जन्माष्टमी", date: "2025-08-16"),
        Holiday(name: "हरितालिका तीज", date: "2025-08-26"),
        Holiday(name: "इन्द्रजात्रा", date: "2025-09-06"),
        Holiday(name: "घटस्थापना", date: "2025-09-22"),
        Holiday(name: "फूलपाती", date: "2025-09-29"),
        Holiday(name: "महाअष्टमी", date: "2025-09-30"),
        Holiday(name: "महानवमी", date: "2025-10-01"),
        Holiday(name: "विजया दशमी", date: "2025-10-02"),
        Holiday(name: "कुकुर तिहार", date: "2025-10-20"),
        Holiday(name: "लक्ष्मी पूजा", date: "2025-10-21"),
        Holiday(name: "गोवर्द्धन पूजा", date: "2025-10-22"),
        Holiday(name: "भाइटीका", date: "2025-10-23"),
        Holiday(name: "छठ पर्व", date: "2025-10-27"),
        Holiday(name: "वसन्त पञ्चमी", date: "2026-01-23"),
        Holiday(name: "महाशिवरात्री", date: "2026-02-15"),
        Holiday(name: "सोनाम ल्होसार", date: "2026-02-19"),
        Holiday(name: "फागु पूर्णिमा (पहाड)", date: "2026-03-03"),
        Holiday(name: "फागु पूर्णिमा (तराई)", date: "2026-03-04"),
        Holiday(name: "घोडेजात्रा", date: "2026-03-19"),
        Holiday(name: "इद उल फित्र", date: "2026-03-21"),
        Holiday(name: "श्री राम नवमी", date: "2026-03-26"),
    ]
}
