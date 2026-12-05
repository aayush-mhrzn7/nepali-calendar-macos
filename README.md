# NepaliCalendar

A minimal Bikram Sambat (Nepali) calendar for the macOS menu bar. SwiftUI + AppKit, no dependencies.

- The menu bar shows today's date, e.g. `१९ मंसिर`. Click it to open the month.
- Each day shows the Nepali date with the Gregorian day beneath it.
- Today is highlighted in blue. Saturdays and Nepali holidays are red; international holidays are orange.
- Click a day to see its holiday name at the bottom. `आज` jumps back to today.
- Supports BS 2000–2090.

## Run

```sh
./build_app.sh
open NepaliCalendar.app
```

Quit from the `…` button in the panel. Run tests with `swift test`.

The release build is about **350 KB** (`NepaliCalendar.app`), or about **85 KB** zipped. It uses the Swift runtime and frameworks built into macOS, so nothing else is bundled.

## Code

The code is kept deliberately small (about 500 lines across five files):

| File | Purpose |
| --- | --- |
| `main.swift` | Menu bar item and the floating panel (kept on screen, closes on outside click) |
| `CalendarView.swift` | The month grid UI |
| `BSCalendar.swift` | BS ↔ Gregorian conversion, weekday, Nepali digits |
| `BSData.swift` | Days in each BS month, 2000–2090 |
| `Holidays.swift` | Bundled holidays and the optional `holidays.json` loader |

## Data

Everything is bundled; the app makes no network calls.

- **Month lengths** come from the open-source [`nepali-date-converter`](https://www.npmjs.com/package/nepali-date-converter) npm package. BS months have no formula, so years past the published calendars are estimates.
- **Fixed holidays** (Nepali New Year, Constitution Day, Christmas, …) repeat every year automatically.
- **Lunar holidays** (Dashain, Tihar, Holi, Eid, …) move every year and are bundled for **BS 2082 only**. They need to be added each year from the government's official holiday list.

## Adding holidays

Create `~/Library/Application Support/NepaliCalendar/holidays.json`. Each entry has a `name` and one of three date kinds:

```json
[
  { "name": "दशैं", "date": "2026-10-21" },
  { "name": "Thanksgiving", "date": "2026-11-26", "international": true },
  { "name": "मेरो दिन", "bs": "05-10" },
  { "name": "Earth Day", "ad": "04-22", "international": true }
]
```

- `date`: one Gregorian date (`yyyy-MM-dd`)
- `bs`: same BS month-day every year (`MM-dd`)
- `ad`: same Gregorian month-day every year (`MM-dd`)
- `international: true` shows it in orange instead of red.

Restart the app after editing.
