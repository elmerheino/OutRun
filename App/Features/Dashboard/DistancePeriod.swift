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


import Foundation
import JoesWorkoutAppCore
import SwiftUI

/// The length of the periods the distance calendar shows.
enum DistancePeriodGranularity: CaseIterable, Hashable, Identifiable {
    
    case day
    case week
    case month
    case year
    
    var id: Self { self }
    
    var component: Calendar.Component {
        switch self {
        case .day: .day
        case .week: .weekOfYear
        case .month: .month
        case .year: .year
        }
    }
    
    var titleKey: LocalizedStringKey {
        switch self {
        case .day: "distance_period_day"
        case .week: "distance_period_week"
        case .month: "distance_period_month"
        case .year: "distance_period_year"
        }
    }
    
    /// All periods from the one containing the start date up to the one containing the end date.
    func periods(from startDate: Date, to endDate: Date, in calendar: Calendar) -> [DistancePeriod] {
        guard var interval = calendar.dateInterval(of: component, for: min(startDate, endDate)) else { return [] }
        var periods: [DistancePeriod] = []
        while interval.start <= endDate {
            periods.append(.init(interval: interval))
            guard let next = calendar.dateInterval(of: component, for: interval.end), next.start > interval.start else { break }
            interval = next
        }
        return periods
    }
}

/// A period of time shown on one page of the distance calendar.
struct DistancePeriod: Hashable, Identifiable {
    
    let interval: DateInterval
    
    var id: Date { interval.start }
    
    /// The start dates of the days in the period.
    func days(in calendar: Calendar) -> [Date] {
        var days: [Date] = []
        var day = calendar.startOfDay(for: interval.start)
        while day < interval.end {
            days.append(day)
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        return days
    }
}

/// The information about a workout needed by the dashboard.
struct DistanceEntry: Identifiable {
    
    let id: Workout.ID
    let type: WorkoutType
    /// The distance in metres.
    let distance: Double
    let startDate: Date
    
    init(workout: Workout) {
        self.id = workout.id
        self.type = workout.type
        self.distance = workout.distance
        self.startDate = workout.startDate
    }
    
    var calendarDayEntry: CalendarDayEntry {
        .init(id: id, type: type)
    }
}

/// The distance of a sport within a period.
struct SportDistance: Identifiable {
    
    let type: WorkoutType
    /// The distance in metres.
    let distance: Double
    let workoutCount: Int
    
    var id: String { type.rawValue }
    
    /// - returns: The distance per sport of the entries, longest first.
    static func totals(of entries: [DistanceEntry]) -> [SportDistance] {
        Dictionary(grouping: entries, by: \.type)
            .map { type, entries in
                SportDistance(type: type, distance: entries.reduce(0) { $0 + $1.distance }, workoutCount: entries.count)
            }
            .sorted { $0.distance > $1.distance }
    }
}
