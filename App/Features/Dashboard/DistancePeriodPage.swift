//
// OutRun
// Copyright (C) 2026 Tim Fraedrich
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program. If not, see https://www.gnu.org/licenses/.
//


import JoesWorkoutAppCore
import SwiftUI

/// One page of the distance calendar: a calendar of the period with the workouts marked, followed by the distance covered per sport.
struct DistancePeriodPage: View {
    
    @Environment(\.calendar) private var calendar
    
    let period: DistancePeriod
    let granularity: DistancePeriodGranularity
    let entriesByDay: [Date: [DistanceEntry]]
    let selectDay: (Date) -> Void
    let selectMonth: (Date) -> Void
    
    private var entries: [DistanceEntry] {
        period.days(in: calendar).flatMap { entriesByDay[$0] ?? [] }
    }
    
    var body: some View {
        let periodEntries = entries
        ScrollView {
            VStack(alignment: .leading, spacing: .regular) {
                Text(title)
                    .font(.headline)
                    .padding(.horizontal, .small)
                calendarContent
                    .padding(.regular)
                    .background()
                    .clipShape(.rect(cornerRadius: .regular))
                summary(of: periodEntries)
            }
            .padding(.horizontal, .regular)
            .padding(.bottom, .regular)
        }
    }
    
    // MARK: Calendar
    
    @ViewBuilder private var calendarContent: some View {
        switch granularity {
        case .day, .week:
            VStack(spacing: .extraSmall) {
                WeekdayHeader()
                if let week = calendar.dateInterval(of: .weekOfYear, for: period.interval.start) {
                    dayGrid(days: DistancePeriod(interval: week).days(in: calendar), leadingPlaceholders: 0)
                }
            }
        case .month:
            VStack(spacing: .extraSmall) {
                WeekdayHeader()
                dayGrid(days: period.days(in: calendar), leadingPlaceholders: leadingPlaceholders(for: period.interval.start))
            }
        case .year:
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Spacing.regular.rawValue), count: 3), spacing: .regular) {
                ForEach(months, id: \.self) { month in
                    Button {
                        selectMonth(month.start)
                    } label: {
                        miniMonth(month)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    @ViewBuilder
    private func dayGrid(days: [Date], leadingPlaceholders: Int) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7), spacing: .extraSmall) {
            ForEach(0..<leadingPlaceholders, id: \.self) { _ in
                Color.clear.frame(height: 44)
            }
            ForEach(days, id: \.self) { day in
                CalendarDayCell(
                    day: calendar.component(.day, from: day),
                    entries: (entriesByDay[day] ?? []).map(\.calendarDayEntry),
                    isToday: calendar.isDateInToday(day),
                    action: { selectDay(day) }
                )
                .frame(height: 44)
                .background {
                    if granularity == .day, calendar.isDate(day, inSameDayAs: period.interval.start) {
                        RoundedRectangle(cornerRadius: 8).strokeBorder(.tint, lineWidth: 2)
                    }
                }
            }
        }
    }
    
    /// The months of the year shown on the page.
    private var months: [DateInterval] {
        DistancePeriodGranularity.month
            .periods(from: period.interval.start, to: period.interval.end.addingTimeInterval(-1), in: calendar)
            .map(\.interval)
    }
    
    @ViewBuilder
    private func miniMonth(_ month: DateInterval) -> some View {
        VStack(alignment: .leading, spacing: .extraSmall) {
            Text(month.start.formatted(.dateTime.month(.abbreviated)))
                .font(.caption)
                .fontWeight(.semibold)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 2), count: 7), spacing: 2) {
                ForEach(0..<leadingPlaceholders(for: month.start), id: \.self) { _ in
                    Color.clear.frame(height: 6)
                }
                ForEach(DistancePeriod(interval: month).days(in: calendar), id: \.self) { day in
                    Circle()
                        .foregroundStyle(entriesByDay[day]?.first?.type.color ?? Color.secondary.opacity(0.15))
                        .frame(width: 6, height: 6)
                        .frame(height: 6)
                }
            }
        }
        .contentShape(.rect)
    }
    
    /// The number of empty cells before the first day of a month, so it lines up with its weekday.
    private func leadingPlaceholders(for monthStart: Date) -> Int {
        let weekday = calendar.component(.weekday, from: monthStart)
        return (weekday - calendar.firstWeekday + 7) % 7
    }
    
    // MARK: Summary
    
    @ViewBuilder
    private func summary(of entries: [DistanceEntry]) -> some View {
        VStack(alignment: .leading, spacing: .regular) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: .extraSmall) {
                    Text("distance_calendar_total")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.secondary)
                    WorkoutMetricText(metricValue: .longDistanceMeasurement(.init(value: entries.reduce(0) { $0 + $1.distance }, unit: .meters)))
                        .font(.title)
                        .fontWeight(.bold)
                        .monospacedDigit()
                }
                Spacer()
                VStack(alignment: .trailing, spacing: .extraSmall) {
                    Text("workouts")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.secondary)
                    Text(entries.count, format: .number)
                        .font(.title)
                        .fontWeight(.bold)
                        .monospacedDigit()
                }
            }
            if entries.isEmpty {
                Text("distance_calendar_no_workouts")
                    .foregroundStyle(.secondary)
            } else {
                SportDistanceList(totals: SportDistance.totals(of: entries))
            }
        }
        .padding(.regular)
        .background()
        .clipShape(.rect(cornerRadius: .regular))
    }
    
    // MARK: Title
    
    private var title: String {
        let interval = period.interval
        return switch granularity {
        case .day:
            interval.start.formatted(.dateTime.weekday(.wide).day().month(.wide).year())
        case .week:
            (interval.start..<interval.end.addingTimeInterval(-1)).formatted(.interval.day().month(.abbreviated).year())
        case .month:
            interval.start.formatted(.dateTime.month(.wide).year())
        case .year:
            interval.start.formatted(.dateTime.year())
        }
    }
}
