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

/// Lists the distance per sport, each with the colour used for the sport in the calendar.
struct SportDistanceList: View {
    
    let totals: [SportDistance]
    
    var body: some View {
        VStack(spacing: .small) {
            ForEach(totals) { total in
                HStack(spacing: .small) {
                    Circle()
                        .foregroundStyle(total.type.color)
                        .frame(width: 8, height: 8)
                    Text(total.type.description)
                        .lineLimit(1)
                    Text(total.workoutCount, format: .number)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 6)
                        .background(.quaternary, in: .capsule)
                    Spacer()
                    WorkoutMetricText(metricValue: .longDistanceMeasurement(.init(value: total.distance, unit: .meters)))
                        .monospacedDigit()
                        .fontWeight(.medium)
                }
            }
        }
    }
}

/// The weekday symbols in the order of the calendar's first weekday, as the header of a calendar grid.
struct WeekdayHeader: View {
    
    @Environment(\.calendar) private var calendar
    
    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7), spacing: 0) {
            ForEach(Array(weekdayLabels.enumerated()), id: \.offset) { _, label in
                Text(label)
                    .lineLimit(1)
                    .font(.caption)
                    .fontWeight(.medium)
                    .minimumScaleFactor(0.5)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
    }
    
    private var weekdayLabels: [String] {
        let symbols = calendar.shortWeekdaySymbols
        let offset = calendar.firstWeekday - 1
        return Array(symbols[offset...] + symbols[..<offset])
    }
}
