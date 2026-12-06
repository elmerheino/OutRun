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
import SwiftData
import SwiftUI

/// Shows whether fitness is being gained, kept or lost, with the weekly ramp rate of the fitness over the last six weeks.
struct TrainingLoadWidget: View {

    /// The number of days the chart shows.
    static let shownDays = 42

    @Environment(\.calendar) private var calendar
    @Query private var workouts: [Workout]
    @State private var days: [TrainingLoadDay] = []

    private let action: () -> Void

    private var recentDays: [TrainingLoadDay] { Array(days.suffix(Self.shownDays)) }

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: .regular) {
                header
                if let today = days.last {
                    TrainingLoadChart(days: recentDays, metric: .trend, isCompact: true)
                        .frame(height: 140)
                    footer(for: today)
                } else {
                    Text("dashboard_training_widget_empty")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.regular)
            .background()
            .clipShape(.rect(cornerRadius: .regular))
            .contentShape(.rect(cornerRadius: .regular))
        }
        .buttonStyle(.plain)
        .task(id: TrainingStressEntry.signature(of: workouts)) {
            days = TrainingStressEntry.trainingLoad(of: workouts.compactMap(TrainingStressEntry.init), in: calendar)
        }
    }

    @ViewBuilder private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: .extraSmall) {
                Text("dashboard_training_widget_title")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
                if let trend = days.last?.trend {
                    Label {
                        Text(trend.titleKey)
                    } icon: {
                        Image(systemName: trend.systemImage)
                            .foregroundStyle(trend.color)
                    }
                    .font(.title2)
                    .fontWeight(.bold)
                }
            }
            Spacer()
            Image(systemName: "chevron.forward")
                .font(.footnote)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder private func footer(for today: TrainingLoadDay) -> some View {
        HStack(spacing: .regular) {
            TrainingLoadValue(titleKey: "training_load_fitness", value: today.fitness, color: TrainingLoadChart.fitnessColor)
            TrainingLoadValue(titleKey: "training_load_ramp_rate", value: today.rampRate, showsSign: true, fractionDigits: 1, color: today.trend.color)
            TrainingLoadValue(titleKey: "training_load_form", value: today.form, showsSign: true, color: today.formZone.color)
        }
    }

    init(action: @escaping () -> Void) {
        self.action = action
        var descriptor = FetchDescriptor<Workout>(
            predicate: #Predicate<Workout> { $0.endDate != nil },
            sortBy: [SortDescriptor(\.startDate, order: .forward)]
        )
        descriptor.propertiesToFetch = [\.id, \.rawType, \.startDate, \.endDate, \.distance, \.lastEditDate]
        descriptor.relationshipKeyPathsForPrefetching = [\.pauses]
        _workouts = Query(descriptor)
    }
}

/// A value of the training load with its title.
struct TrainingLoadValue: View {

    let titleKey: LocalizedStringKey
    let value: Double
    var showsSign: Bool = false
    var fractionDigits: Int = 0
    var color: Color? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: .extraSmall) {
                if let color {
                    Circle().fill(color).frame(width: 7, height: 7)
                }
                Text(titleKey)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Text(value, format: .number.precision(.fractionLength(fractionDigits)).sign(strategy: showsSign ? .always(includingZero: false) : .automatic))
                .font(.headline)
                .monospacedDigit()
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
