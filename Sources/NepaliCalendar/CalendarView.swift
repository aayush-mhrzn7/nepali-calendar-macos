import SwiftUI

struct CalendarView: View {
    @State private var today = BSCalendar.today()
    @State private var shown = BSCalendar.today().with(day: 1)
    @State private var selected = BSCalendar.today()

    /// Month as weeks of 7; nil = empty cell.
    private var weeks: [[BSDate?]] {
        let lead = BSCalendar.weekday(of: shown)
        let len = BSCalendar.daysInMonth(year: shown.year, month: shown.month)
        var cells: [BSDate?] = Array(repeating: nil, count: lead) + (1...len).map { shown.with(day: $0) }
        cells += Array(repeating: nil, count: (7 - cells.count % 7) % 7)
        return stride(from: 0, to: cells.count, by: 7).map { Array(cells[$0..<$0 + 7]) }
    }

    var body: some View {
        VStack(spacing: 12) {
            header
            VStack(spacing: 2) {
                row(BSCalendar.weekdayNames.indices.map { i in
                    Text(BSCalendar.weekdayNames[i])
                        .font(.caption.weight(.medium))
                        .foregroundStyle((i == 0 || i == 6) ? Color.red : Color.secondary)
                        .padding(.bottom, 2)
                })
                ForEach(weeks.indices, id: \.self) { w in
                    row(weeks[w].map { d in Group { if let d { cell(d) } else { Color.clear.frame(height: 40) } } })
                }
            }
            footer
        }
        .padding(16)
        .frame(width: 308)
        .onReceive(NotificationCenter.default.publisher(for: .panelWillShow)) { _ in goToday() }
        .onChange(of: shown) { _ in
            DispatchQueue.main.async { NotificationCenter.default.post(name: .panelNeedsResize, object: nil) }
        }
    }

    private func row<V: View>(_ items: [V]) -> some View {
        HStack(spacing: 0) {
            ForEach(items.indices, id: \.self) { items[$0].frame(maxWidth: .infinity) }
        }
    }

    private func goToday() {
        today = BSCalendar.today(); shown = today.with(day: 1); selected = today
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 1) {
                Text("\(BSCalendar.monthNames[shown.month - 1]) \(BSCalendar.nepaliDigits(shown.year))")
                    .font(.title2.weight(.semibold))
                Text(gregorianRange).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            HStack(spacing: 2) {
                navButton("chevron.left") { shown = BSCalendar.addMonths(shown, -1) }
                Button("आज", action: goToday)
                    .buttonStyle(.plain).font(.subheadline.weight(.medium)).padding(.horizontal, 6)
                navButton("chevron.right") { shown = BSCalendar.addMonths(shown, 1) }
            }
        }
    }

    private func navButton(_ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 13, weight: .semibold))
                .frame(width: 24, height: 24).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var gregorianRange: String {
        let a = BSCalendar.toGregorian(shown)
        let b = BSCalendar.toGregorian(shown.with(day: BSCalendar.daysInMonth(year: shown.year, month: shown.month)))
        let ma = BSCalendar.gregorianMonthShort[a.month - 1], mb = BSCalendar.gregorianMonthShort[b.month - 1]
        if a.year == b.year { return a.month == b.month ? "\(ma) \(a.year)" : "\(ma) – \(mb) \(a.year)" }
        return "\(ma) \(a.year) – \(mb) \(b.year)"
    }

    private func cell(_ date: BSDate) -> some View {
        let isToday = date == today
        let holidays = HolidayStore.shared.holidays(on: date)
        let isRed = [0, 6].contains(BSCalendar.weekday(of: date)) || holidays.contains { !$0.isInternational }
        let tint: Color? = isRed ? .red : (holidays.isEmpty ? nil : .orange)

        return Button { selected = date } label: {
            VStack(spacing: 0) {
                Text(BSCalendar.nepaliDigits(date.day))
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(isToday ? .white : tint ?? .primary)
                Text("\(BSCalendar.toGregorian(date).day)")
                    .font(.system(size: 9))
                    .foregroundStyle(isToday ? .white.opacity(0.8) : .secondary)
            }
            .frame(width: 38, height: 38)
            .background {
                if isToday { Circle().fill(Color.accentColor) }
                else if date == selected { Circle().fill(Color.primary.opacity(0.1)) }
            }
            .overlay(alignment: .bottom) {
                if !holidays.isEmpty && !isToday, let tint { Circle().fill(tint).frame(width: 3.5, height: 3.5).offset(y: 3) }
            }
            .frame(height: 40)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var footer: some View {
        HStack {
            HolidayStore.shared.holidays(on: selected).enumerated().reduce(Text("")) { acc, item in
                acc + Text(item.offset > 0 ? " · " : "")
                    + Text(item.element.name).foregroundColor(item.element.isInternational ? .orange : .red)
            }
            .font(.footnote).lineLimit(1)
            Spacer()
            Menu {
                Button("Quit NepaliCalendar") { NSApp.terminate(nil) }
            } label: {
                Image(systemName: "ellipsis.circle").font(.system(size: 14))
            }
            .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
        }
        .frame(minHeight: 22)
    }
}

extension Notification.Name {
    static let panelWillShow = Notification.Name("panelWillShow")
    static let panelNeedsResize = Notification.Name("panelNeedsResize")
}
