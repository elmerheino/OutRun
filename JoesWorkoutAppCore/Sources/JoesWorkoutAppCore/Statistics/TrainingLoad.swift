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

/// The fitness, fatigue and form on one day, as in the performance management chart (PMC) by Coggan, which is based on Banister's
/// impulse-response model.
///
/// Every workout adds its training stress score (TSS) to two exponentially weighted moving averages of the daily stress: fitness
/// (chronic training load, CTL) with a time constant of 42 days and fatigue (acute training load, ATL) with a time constant of 7 days.
/// Form (training stress balance, TSB) is the difference between the two on the day before, and the ramp rate is the change of the
/// fitness within a week, which tells whether fitness is gained, kept or lost.
public struct TrainingLoadDay: Hashable, Identifiable, Sendable {

    /// The start of the day.
    public let date: Date
    /// The sum of the training stress scores of the workouts on the day.
    public let stressScore: Double
    /// The chronic training load (CTL) at the end of the day.
    public let fitness: Double
    /// The acute training load (ATL) at the end of the day.
    public let fatigue: Double
    /// The training stress balance (TSB) at the start of the day, the fitness minus the fatigue at the end of the day before.
    public let form: Double
    /// The change of the fitness within the last seven days.
    public let rampRate: Double

    public var id: Date { date }

    /// Whether fitness is gained, kept or lost, judged by the ramp rate.
    public var trend: TrainingTrend { .init(rampRate: rampRate) }

    /// How rested or fatigued the body is, judged by the form.
    public var formZone: TrainingFormZone { .init(form: form) }

    public init(date: Date, stressScore: Double, fitness: Double, fatigue: Double, form: Double, rampRate: Double) {
        self.date = date
        self.stressScore = stressScore
        self.fitness = fitness
        self.fatigue = fatigue
        self.form = form
        self.rampRate = rampRate
    }
}

/// Whether fitness is gained, kept or lost, judged by the weekly ramp rate of the fitness (CTL).
///
/// A ramp rate of up to about 8 CTL points per week is commonly considered sustainable; faster increases raise the risk of
/// overreaching and injury.
public enum TrainingTrend: Int, CaseIterable, Comparable, Sendable {

    case losing
    case maintaining
    case gaining
    case overreaching

    /// The lowest ramp rate of the trend, `nil` if it has no lower bound.
    public var lowerBound: Double? {
        switch self {
        case .losing: nil
        case .maintaining: -2
        case .gaining: 2
        case .overreaching: 8
        }
    }

    /// The ramp rate the trend ends at, `nil` if it has no upper bound.
    public var upperBound: Double? {
        switch self {
        case .losing: -2
        case .maintaining: 2
        case .gaining: 8
        case .overreaching: nil
        }
    }

    public init(rampRate: Double) {
        self = Self.allCases.first { trend in
            trend.upperBound.map { rampRate < $0 } ?? true
        } ?? .overreaching
    }

    public static func < (lhs: TrainingTrend, rhs: TrainingTrend) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// How rested or fatigued the body is, judged by the form (TSB), with the zones commonly used with the performance management chart.
public enum TrainingFormZone: Int, CaseIterable, Comparable, Sendable {

    /// So much more fatigue than fitness that the risk of overtraining and injury is high.
    case highRisk
    /// Fatigue from training enough to build fitness.
    case optimal
    /// Neither enough stress to build fitness nor rested.
    case neutral
    /// Rested, ready for a race.
    case fresh
    /// Rested for so long that fitness is being lost.
    case transition

    /// The lowest form of the zone, `nil` if it has no lower bound.
    public var lowerBound: Double? {
        switch self {
        case .highRisk: nil
        case .optimal: -30
        case .neutral: -10
        case .fresh: 5
        case .transition: 25
        }
    }

    /// The form the zone ends at, `nil` if it has no upper bound.
    public var upperBound: Double? {
        switch self {
        case .highRisk: -30
        case .optimal: -10
        case .neutral: 5
        case .fresh: 25
        case .transition: nil
        }
    }

    public init(form: Double) {
        self = Self.allCases.first { zone in
            zone.upperBound.map { form < $0 } ?? true
        } ?? .transition
    }

    public static func < (lhs: TrainingFormZone, rhs: TrainingFormZone) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

extension Calculation {

    /// The time constant of the fitness (CTL) in days.
    public static let fitnessTimeConstant: Double = 42
    /// The time constant of the fatigue (ATL) in days.
    public static let fatigueTimeConstant: Double = 7
    /// The number of days the ramp rate compares the fitness over.
    public static let rampRateDays: Int = 7

    /// Calculates the fitness, fatigue and form for every day from the first workout up to the provided date, following the
    /// performance management chart. Fitness and fatigue start at zero on the day of the first workout, so they need a few weeks of
    /// history to become meaningful.
    /// - parameter stressScores: The start date and training stress score of each workout, in any order.
    /// - parameter endDate: The last day to calculate the load for, usually today.
    /// - returns: One entry per day in chronological order, empty if there are no workouts before the end date.
    public static func calculateTrainingLoad(
        stressScores: [(date: Date, stressScore: Double)],
        through endDate: Date,
        calendar: Calendar
    ) -> [TrainingLoadDay] {
        var dailyStress: [Date: Double] = [:]
        for (date, stressScore) in stressScores where stressScore.isFinite && stressScore > 0 {
            dailyStress[calendar.startOfDay(for: date), default: 0] += stressScore
        }
        let lastDay = calendar.startOfDay(for: endDate)
        guard var day = dailyStress.keys.min(), day <= lastDay else { return [] }

        let fitnessWeight = 1 - exp(-1 / fitnessTimeConstant)
        let fatigueWeight = 1 - exp(-1 / fatigueTimeConstant)
        var fitness: Double = 0
        var fatigue: Double = 0
        var days: [TrainingLoadDay] = []
        while day <= lastDay {
            let stressScore = dailyStress[day] ?? 0
            let form = fitness - fatigue
            fitness += (stressScore - fitness) * fitnessWeight
            fatigue += (stressScore - fatigue) * fatigueWeight
            let previousFitness = days.count >= rampRateDays ? days[days.count - rampRateDays].fitness : 0
            days.append(.init(
                date: day,
                stressScore: stressScore,
                fitness: fitness,
                fatigue: fatigue,
                form: form,
                rampRate: fitness - previousFitness
            ))
            guard let nextDay = calendar.date(byAdding: .day, value: 1, to: day), nextDay > day else { break }
            day = nextDay
        }
        return days
    }
}
