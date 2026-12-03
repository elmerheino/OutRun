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


import Charts
import JoesWorkoutAppCore
import SwiftData
import SwiftUI

/// Shows the distance covered within a year, by month and by sport.
struct YearDistanceWidget: View {
    
    @Environment(\.locale) private var locale
    @Environment(\.calendar) private var calendar
    @Environment(UserPreferences.self) private var userPreferences
    @Query private var workouts: [Workout]
    
    private let year: DateInterval
    private let action: () -> Void
    
    private var entries: [DistanceEntry] { workouts.map(DistanceEntry.init) }
    private var totalDistance: Double { entries.reduce(0) { $0 + $1.distance } }
    private var yearTitle: String { year.start.formatted(.dateTime.year()) }
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: .regular) {
                header
                if entries.isEmpty {
                    Text("dashboard_distance_widget_empty")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    chart
                        .frame(height: 140)
                    SportDistanceList(totals: SportDistance.totals(of: entries))
                }
            }
            .padding(.regular)
            .background()
            .clipShape(.rect(cornerRadius: .regular))
            .contentShape(.rect(cornerRadius: .regular))
        }
        .buttonStyle(.plain)
    }
    
    @ViewBuilder private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: .extraSmall) {
                Text("dashboard_distance_widget_title \(yearTitle)")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
                WorkoutMetricText(metricValue: .longDistanceMeasurement(.init(value: totalDistance, unit: .meters)))
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .monospacedDigit()
            }
            Spacer()
            Image(systemName: "chevron.forward")
                .font(.footnote)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
        }
    }
    
    @ViewBuilder private var chart: some View {
        let distanceUnit = userPreferences.safeDistanceUnit(for: locale)
        Chart(monthlyDistances(in: distanceUnit)) { monthlyDistance in
            BarMark(
                x: .value("month", monthlyDistance.month, unit: .month),
                y: .value("distance", monthlyDistance.distance)
            )
            .foregroundStyle(monthlyDistance.type.color)
        }
        .chartXScale(domain: year.start...year.end)
        .chartXAxis {
            AxisMarks(values: .stride(by: .month)) { _ in
                AxisValueLabel(format: .dateTime.month(.narrow), centered: true)
            }
        }
        .chartYAxis {
            AxisMarks(position: .trailing) { _ in
                AxisGridLine()
                AxisValueLabel()
            }
        }
    }
    
    /// - returns: The distance per month and sport converted to the provided unit.
    private func monthlyDistances(in unit: UnitLength) -> [MonthlyDistance] {
        let grouped = Dictionary(grouping: entries) { entry in
            MonthlyDistance.Key(month: calendar.dateInterval(of: .month, for: entry.startDate)?.start ?? entry.startDate, type: entry.type)
        }
        return grouped
            .map { key, entries in
                let metres = entries.reduce(0) { $0 + $1.distance }
                return MonthlyDistance(
                    month: key.month,
                    type: key.type,
                    distance: Measurement(value: metres, unit: UnitLength.meters).converted(to: unit).value
                )
            }
            .sorted { ($0.month, $0.type.rawValue) < ($1.month, $1.type.rawValue) }
    }
    
    init(year: DateInterval, action: @escaping () -> Void) {
        self.year = year
        self.action = action
        let startDate = year.start
        let endDate = year.end
        var descriptor = FetchDescriptor<Workout>(
            predicate: #Predicate { $0.endDate != nil && $0.startDate >= startDate && $0.startDate < endDate },
            sortBy: [SortDescriptor(\.startDate, order: .forward)]
        )
        descriptor.propertiesToFetch = [\.id, \.rawType, \.startDate, \.distance]
        _workouts = Query(descriptor)
    }
    
    private struct MonthlyDistance: Identifiable {
        
        struct Key: Hashable {
            let month: Date
            let type: WorkoutType
        }
        
        let month: Date
        let type: WorkoutType
        /// The distance in the users distance unit.
        let distance: Double
        
        var id: String { "\(month.timeIntervalSinceReferenceDate)-\(type.rawValue)" }
    }
}
