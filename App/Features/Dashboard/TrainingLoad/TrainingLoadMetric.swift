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

/// The value of the training load a chart shows.
enum TrainingLoadMetric: CaseIterable, Hashable, Identifiable {

    /// The weekly ramp rate of the fitness, with the zones of gaining, keeping and losing fitness.
    case trend
    /// The form (TSB), with the zones from high risk to transition.
    case form
    /// The fitness (CTL) and fatigue (ATL).
    case fitness
    /// The training stress score per week.
    case stress

    var id: Self { self }

    var titleKey: LocalizedStringKey {
        switch self {
        case .trend: "training_load_metric_trend"
        case .form: "training_load_metric_form"
        case .fitness: "training_load_metric_fitness"
        case .stress: "training_load_metric_stress"
        }
    }

    var descriptionKey: LocalizedStringKey {
        switch self {
        case .trend: "training_load_metric_trend_description"
        case .form: "training_load_metric_form_description"
        case .fitness: "training_load_metric_fitness_description"
        case .stress: "training_load_metric_stress_description"
        }
    }

    /// The zones drawn behind the chart, empty if the metric has none.
    var zones: [TrainingLoadZone] {
        switch self {
        case .trend: TrainingTrend.allCases.map(TrainingLoadZone.init)
        case .form: TrainingFormZone.allCases.map(TrainingLoadZone.init)
        case .fitness, .stress: []
        }
    }

    /// The value of a day shown as a line, `nil` for metrics not shown as a single line.
    func value(of day: TrainingLoadDay) -> Double? {
        switch self {
        case .trend: day.rampRate
        case .form: day.form
        case .fitness, .stress: nil
        }
    }
}

/// A range of values of a metric drawn as a coloured band behind a chart.
struct TrainingLoadZone: Identifiable {

    let id: Int
    let titleKey: LocalizedStringKey
    let descriptionKey: LocalizedStringKey
    let color: Color
    /// The lowest value of the zone, `nil` if it has no lower bound.
    let lowerBound: Double?
    /// The value the zone ends at, `nil` if it has no upper bound.
    let upperBound: Double?

    func contains(_ value: Double) -> Bool {
        (lowerBound.map { value >= $0 } ?? true) && (upperBound.map { value < $0 } ?? true)
    }

    init(trend: TrainingTrend) {
        self.id = trend.rawValue
        self.titleKey = trend.titleKey
        self.descriptionKey = trend.descriptionKey
        self.color = trend.color
        self.lowerBound = trend.lowerBound
        self.upperBound = trend.upperBound
    }

    init(formZone: TrainingFormZone) {
        self.id = formZone.rawValue
        self.titleKey = formZone.titleKey
        self.descriptionKey = formZone.descriptionKey
        self.color = formZone.color
        self.lowerBound = formZone.lowerBound
        self.upperBound = formZone.upperBound
    }
}

extension TrainingTrend {

    var titleKey: LocalizedStringKey {
        switch self {
        case .losing: "training_trend_losing"
        case .maintaining: "training_trend_maintaining"
        case .gaining: "training_trend_gaining"
        case .overreaching: "training_trend_overreaching"
        }
    }

    var descriptionKey: LocalizedStringKey {
        switch self {
        case .losing: "training_trend_losing_description"
        case .maintaining: "training_trend_maintaining_description"
        case .gaining: "training_trend_gaining_description"
        case .overreaching: "training_trend_overreaching_description"
        }
    }

    var color: Color {
        switch self {
        case .losing: .blue
        case .maintaining: .yellow
        case .gaining: .green
        case .overreaching: .red
        }
    }

    var systemImage: String {
        switch self {
        case .losing: "arrow.down.right"
        case .maintaining: "arrow.right"
        case .gaining: "arrow.up.right"
        case .overreaching: "exclamationmark.triangle"
        }
    }
}

extension TrainingFormZone {

    var titleKey: LocalizedStringKey {
        switch self {
        case .highRisk: "training_form_high_risk"
        case .optimal: "training_form_optimal"
        case .neutral: "training_form_neutral"
        case .fresh: "training_form_fresh"
        case .transition: "training_form_transition"
        }
    }

    var descriptionKey: LocalizedStringKey {
        switch self {
        case .highRisk: "training_form_high_risk_description"
        case .optimal: "training_form_optimal_description"
        case .neutral: "training_form_neutral_description"
        case .fresh: "training_form_fresh_description"
        case .transition: "training_form_transition_description"
        }
    }

    var color: Color {
        switch self {
        case .highRisk: .red
        case .optimal: .green
        case .neutral: .gray
        case .fresh: .blue
        case .transition: .yellow
        }
    }
}

/// The span of time the training load scene shows.
enum TrainingLoadPeriod: CaseIterable, Hashable, Identifiable {

    case sixWeeks
    case threeMonths
    case sixMonths
    case year
    case all

    var id: Self { self }

    var titleKey: LocalizedStringKey {
        switch self {
        case .sixWeeks: "training_load_period_six_weeks"
        case .threeMonths: "training_load_period_three_months"
        case .sixMonths: "training_load_period_six_months"
        case .year: "training_load_period_year"
        case .all: "training_load_period_all"
        }
    }

    /// The first day of the period ending on the provided day, `nil` if the period has no start.
    func startDate(endingOn endDate: Date, in calendar: Calendar) -> Date? {
        let day = calendar.startOfDay(for: endDate)
        return switch self {
        case .sixWeeks: calendar.date(byAdding: .day, value: -41, to: day)
        case .threeMonths: calendar.date(byAdding: .month, value: -3, to: day)
        case .sixMonths: calendar.date(byAdding: .month, value: -6, to: day)
        case .year: calendar.date(byAdding: .year, value: -1, to: day)
        case .all: nil
        }
    }
}

/// The information about a workout needed for the training load.
struct TrainingStressEntry: Identifiable {

    let id: Workout.ID
    let type: WorkoutType
    let startDate: Date
    /// The training stress score estimated from the metabolic equivalent.
    let stressScore: Double

    init?(workout: Workout) {
        guard let stressScore = Calculation.calculateStressScore(for: workout) else { return nil }
        self.id = workout.id
        self.type = workout.type
        self.startDate = workout.startDate
        self.stressScore = stressScore
    }

    /// - returns: The training load for every day from the first entry up to today.
    static func trainingLoad(of entries: [TrainingStressEntry], in calendar: Calendar) -> [TrainingLoadDay] {
        Calculation.calculateTrainingLoad(
            stressScores: entries.map { (date: $0.startDate, stressScore: $0.stressScore) },
            through: .now,
            calendar: calendar
        )
    }

    /// Identifies the state of the workouts the training load depends on, so it can be recalculated when they change.
    static func signature(of workouts: [Workout]) -> Int {
        var hasher = Hasher()
        for workout in workouts {
            hasher.combine(workout.id)
            hasher.combine(workout.lastEditDate)
        }
        return hasher.finalize()
    }
}
