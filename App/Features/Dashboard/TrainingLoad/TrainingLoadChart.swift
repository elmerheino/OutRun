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
import SwiftUI

/// Shows a metric of the training load over time, with its zones highlighted in the background.
struct TrainingLoadChart: View {

    static let fitnessColor: Color = .blue
    static let fatigueColor: Color = .pink
    static let stressColor: Color = .orange

    @Environment(\.calendar) private var calendar

    let days: [TrainingLoadDay]
    let metric: TrainingLoadMetric
    /// Whether the chart is shown small, with fewer axis labels.
    var isCompact: Bool = false
    /// The selected day, if the chart can be selected.
    var selection: Binding<Date?>? = nil

    private var dateDomain: ClosedRange<Date> {
        let start = days.first?.date ?? .now
        let end = days.last?.date ?? start
        return start...max(end, start.addingTimeInterval(1))
    }

    private var selectedDay: TrainingLoadDay? {
        guard let date = selection?.wrappedValue else { return nil }
        let day = calendar.startOfDay(for: date)
        return days.last { $0.date <= day } ?? days.first
    }

    var body: some View {
        if let selection {
            chart.chartXSelection(value: selection)
        } else {
            chart
        }
    }

    @ViewBuilder private var chart: some View {
        switch metric {
        case .trend, .form: zonedChart
        case .fitness: fitnessChart
        case .stress: stressChart
        }
    }

    // MARK: Zoned

    @ViewBuilder private var zonedChart: some View {
        let domain = valueDomain
        Chart {
            ForEach(metric.zones) { zone in
                RectangleMark(
                    xStart: .value("date", dateDomain.lowerBound),
                    xEnd: .value("date", dateDomain.upperBound),
                    yStart: .value("value", max(zone.lowerBound ?? domain.lowerBound, domain.lowerBound)),
                    yEnd: .value("value", min(zone.upperBound ?? domain.upperBound, domain.upperBound))
                )
                .foregroundStyle(zone.color.opacity(0.2))
            }
            ForEach(days) { day in
                LineMark(
                    x: .value("date", day.date),
                    y: .value("value", metric.value(of: day) ?? 0),
                    series: .value("series", "value")
                )
                .foregroundStyle(Color.primary)
                .lineStyle(.init(lineWidth: 2, lineCap: .round, lineJoin: .round))
                .interpolationMethod(.monotone)
            }
            if let day = selectedDay ?? (isCompact ? days.last : nil) {
                if selectedDay != nil {
                    RuleMark(x: .value("date", day.date))
                        .foregroundStyle(Color.secondary)
                        .lineStyle(.init(lineWidth: 1, dash: [3, 3]))
                }
                PointMark(x: .value("date", day.date), y: .value("value", metric.value(of: day) ?? 0))
                    .foregroundStyle(Color.primary)
                    .symbolSize(isCompact ? 30 : 50)
            }
        }
        .chartXScale(domain: dateDomain)
        .chartYScale(domain: domain)
        .chartXAxis { dateAxis }
        .chartYAxis {
            AxisMarks(position: .trailing, values: zoneBoundaries) { _ in
                AxisGridLine()
                AxisValueLabel()
            }
        }
        .chartLegend(.hidden)
    }

    /// The values the zones meet at, labelled on the axis.
    private var zoneBoundaries: [Double] {
        metric.zones.compactMap(\.upperBound)
    }

    /// The range of values shown: every zone with some room around it, widened to the values of the days.
    private var valueDomain: ClosedRange<Double> {
        let boundaries = zoneBoundaries
        let values = days.compactMap(metric.value(of:))
        let lowestBoundary = boundaries.min() ?? 0
        let highestBoundary = boundaries.max() ?? 0
        let margin = max((highestBoundary - lowestBoundary) / Double(max(boundaries.count, 1)), 1)
        let lower = min(values.min() ?? 0, lowestBoundary - margin)
        let upper = max(values.max() ?? 0, highestBoundary + margin)
        let padding = (upper - lower) * 0.05
        return (lower - padding)...(upper + padding)
    }

    // MARK: Fitness

    @ViewBuilder private var fitnessChart: some View {
        Chart {
            ForEach(days) { day in
                AreaMark(
                    x: .value("date", day.date),
                    y: .value("value", day.fitness)
                )
                .foregroundStyle(Self.fitnessColor.opacity(0.15))
                .interpolationMethod(.monotone)
                LineMark(
                    x: .value("date", day.date),
                    y: .value("value", day.fitness),
                    series: .value("series", "fitness")
                )
                .foregroundStyle(Self.fitnessColor)
                .lineStyle(.init(lineWidth: 2, lineCap: .round, lineJoin: .round))
                .interpolationMethod(.monotone)
                LineMark(
                    x: .value("date", day.date),
                    y: .value("value", day.fatigue),
                    series: .value("series", "fatigue")
                )
                .foregroundStyle(Self.fatigueColor)
                .lineStyle(.init(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                .interpolationMethod(.monotone)
            }
            if let selectedDay {
                RuleMark(x: .value("date", selectedDay.date))
                    .foregroundStyle(Color.secondary)
                    .lineStyle(.init(lineWidth: 1, dash: [3, 3]))
            }
        }
        .chartXScale(domain: dateDomain)
        .chartXAxis { dateAxis }
        .chartYAxis {
            AxisMarks(position: .trailing) { _ in
                AxisGridLine()
                AxisValueLabel()
            }
        }
        .chartLegend(.hidden)
    }

    // MARK: Stress

    @ViewBuilder private var stressChart: some View {
        Chart {
            ForEach(weeklyStress) { week in
                BarMark(
                    x: .value("date", week.week, unit: .weekOfYear),
                    y: .value("value", week.stressScore)
                )
                .foregroundStyle(Self.stressColor.opacity(isSelected(week.week) ? 1 : selectedDay == nil ? 0.85 : 0.4))
            }
        }
        .chartXAxis { dateAxis }
        .chartYAxis {
            AxisMarks(position: .trailing) { _ in
                AxisGridLine()
                AxisValueLabel()
            }
        }
        .chartLegend(.hidden)
    }

    /// The sum of the training stress scores per week.
    private var weeklyStress: [WeeklyStress] {
        let grouped = Dictionary(grouping: days) { day in
            calendar.dateInterval(of: .weekOfYear, for: day.date)?.start ?? day.date
        }
        return grouped
            .map { week, days in WeeklyStress(week: week, stressScore: days.reduce(0) { $0 + $1.stressScore }) }
            .sorted { $0.week < $1.week }
    }

    private func isSelected(_ week: Date) -> Bool {
        guard let selectedDay else { return false }
        return calendar.isDate(selectedDay.date, equalTo: week, toGranularity: .weekOfYear)
    }

    private struct WeeklyStress: Identifiable {
        let week: Date
        let stressScore: Double
        var id: Date { week }
    }
    
    // MARK: Axis

    private var dateAxis: some AxisContent {
        AxisMarks(values: .automatic(desiredCount: isCompact ? 3 : 5)) { _ in
            AxisGridLine()
            AxisValueLabel(format: dateFormat)
        }
    }

    private var dateFormat: Date.FormatStyle {
        let span = dateDomain.upperBound.timeIntervalSince(dateDomain.lowerBound)
        return span > 400 * 24 * 3600 ? .dateTime.month(.abbreviated).year(.twoDigits) : .dateTime.day().month(.abbreviated)
    }
}
