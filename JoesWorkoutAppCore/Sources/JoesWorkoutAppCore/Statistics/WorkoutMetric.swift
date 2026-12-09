//
// OutRun
// Copyright (C) 2025 Tim Fraedrich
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

public enum WorkoutMetric: CaseIterable, CustomStringConvertible, Sendable {
    
    case type
    case distance
    case ascent
    case descent
    case repetitions
    case date
    case activeDuration
    case pauseDuration
    case pace
    case startTime
    case endTime
    case averageHeartRate
    case maximumHeartRate
    case averageSpeed
    case topSpeed
    case energy
    case energyPerMinute
    case split
    case strokeRate
    case averagePower
    case distancePerStroke
    case skiRuns
    case exercises
    case sets
    case volume
    
    public var description: String {
        switch self {
        case .type: .init(localized: "workout_metric_type", bundle: .module)
        case .distance: .init(localized: "workout_metric_distance", bundle: .module)
        case .ascent: .init(localized: "workout_metric_ascent", bundle: .module)
        case .descent: .init(localized: "workout_metric_descent", bundle: .module)
        case .repetitions: .init(localized: "workout_metric_repetitions", bundle: .module)
        case .date: .init(localized: "workout_metric_date", bundle: .module)
        case .activeDuration: .init(localized: "workout_metric_active_duration", bundle: .module)
        case .pauseDuration: .init(localized: "workout_metric_pause_duration", bundle: .module)
        case .pace: .init(localized: "workout_metric_pace", bundle: .module)
        case .startTime: .init(localized: "workout_metric_start_time", bundle: .module)
        case .endTime: .init(localized: "workout_metric_end_time", bundle: .module)
        case .averageHeartRate: .init(localized: "workout_metric_average_heart_rate", bundle: .module)
        case .maximumHeartRate: .init(localized: "workout_metric_maximum_heart_rate", bundle: .module)
        case .averageSpeed: .init(localized: "workout_metric_average_speed", bundle: .module)
        case .topSpeed: .init(localized: "workout_metric_top_speed", bundle: .module)
        case .energy: .init(localized: "workout_metric_energy", bundle: .module)
        case .energyPerMinute: .init(localized: "workout_metric_energy_per_minute", bundle: .module)
        case .split: .init(localized: "workout_metric_split", bundle: .module)
        case .strokeRate: .init(localized: "workout_metric_stroke_rate", bundle: .module)
        case .averagePower: .init(localized: "workout_metric_average_power", bundle: .module)
        case .distancePerStroke: .init(localized: "workout_metric_distance_per_stroke", bundle: .module)
        case .skiRuns: .init(localized: "workout_metric_ski_runs", bundle: .module)
        case .exercises: .init(localized: "workout_metric_exercises", bundle: .module)
        case .sets: .init(localized: "workout_metric_sets", bundle: .module)
        case .volume: .init(localized: "workout_metric_volume", bundle: .module)
        }
    }
    
    public func description(for workoutType: WorkoutType) -> String {
        switch self {
        case .repetitions:
            switch workoutType.repetitionKind {
            case .steps: .init(localized: "workout_metric_repetitions_steps", bundle: .module)
            case .cycleStrokes: .init(localized: "workout_metric_repetitions_cycle_strokes", bundle: .module)
            case .strokes: .init(localized: "workout_metric_repetitions_strokes", bundle: .module)
            case .lifts: .init(localized: "workout_metric_repetitions_lifts", bundle: .module)
            }
        case .split where workoutType == .indoorRowing:
            .init(localized: "workout_metric_split_rowing", bundle: .module)
        case .split where workoutType == .poolSwimming:
            .init(localized: "workout_metric_split_swimming", bundle: .module)
        default:
            description
        }
    }
    
    // TODO: add caching (uuid_lasteditdate_metric)
    public func value(for workout: any WorkoutProtocol) -> ValueRepresentation? {
        switch self {
        case .type:
            .type(workout.type)
        case .distance:
            .longDistanceMeasurement(.init(value: workout.distance, unit: .meters))
        case .ascent:
            if let ascent = elevation(for: workout)?.ascent {
                .shortDistanceMeasurement(.init(value: Double(ascent), unit: .meters))
            } else {
                nil
            }
        case .descent:
            if let descent = elevation(for: workout)?.descent {
                .shortDistanceMeasurement(.init(value: Double(descent), unit: .meters))
            } else {
                nil
            }
        case .repetitions:
            if let repetitions = workout.repetitions {
                .integerValue(repetitions)
            } else {
                nil
            }
        case .date:
            .day(workout.startDate)
        case .activeDuration:
            if let duration = activeDuration(for: workout) {
                .duration(duration)
            } else {
                nil
            }
        case .pauseDuration:
            if let pauseDuration = pauseDuration(for: workout) as Optional, pauseDuration > .zero {
                .duration(pauseDuration)
            } else {
                nil
            }
        case .pace:
            .paceMeasurement(averageSpeed(for: workout))
        case .startTime:
            .timeOfDay(workout.startDate)
        case .endTime:
            if let endDate = workout.endDate {
                .timeOfDay(endDate)
            } else {
                nil
            }
        case .averageHeartRate:
            if let averageHeartRate = averageHeartRate(for: workout) {
                .heartRate(averageHeartRate)
            } else {
                nil
            }
        case .maximumHeartRate:
            if let maximumHeartRate = maximumHeartRate(for: workout) {
                .heartRate(maximumHeartRate)
            } else {
                nil
            }
        case .averageSpeed:
            .speedMeasurement(averageSpeed(for: workout))
        case .topSpeed:
            if let topSpeed = topSpeed(for: workout) {
                .speedMeasurement(topSpeed)
            } else {
                nil
            }
        case .energy:
            if let energy = workout.energy {
                .energyMeasurement(.init(value: energy, unit: .joules))
            } else {
                nil
            }
        case .energyPerMinute:
            if let energyPerMinute = energyPerMinute(for: workout) {
                .energyMeasurement(energyPerMinute)
            } else {
                nil
            }
        case .split:
            if let splitDistance = workout.type.splitDistance, workout.distance > 0 {
                .split(averageSpeed(for: workout), distance: splitDistance)
            } else {
                nil
            }
        case .strokeRate:
            if workout.type.repetitionKind == .strokes,
               let strokeRate = Calculation.calculateRepetitionsPerMinute(repetitions: workout.repetitions, activeDuration: activeDuration(for: workout)) {
                .ratePerMinute(strokeRate)
            } else {
                nil
            }
        case .averagePower:
            if workout.type == .indoorRowing, let power = Calculation.calculateRowingPower(averageSpeed: averageSpeed(for: workout)) {
                .power(power)
            } else {
                nil
            }
        case .distancePerStroke:
            if workout.type.repetitionKind == .strokes,
               let distancePerStroke = Calculation.calculateDistancePerRepetition(distance: workout.distance, repetitions: workout.repetitions) {
                .shortDistanceMeasurement(distancePerStroke)
            } else {
                nil
            }
        case .skiRuns:
            if workout.type == .downhillSkiing, let runs = Calculation.calculateSkiRuns(from: workout.route) {
                .integerValue(runs)
            } else {
                nil
            }
        case .exercises:
            if !workout.exercises.isEmpty {
                .integerValue(workout.exercises.count)
            } else {
                nil
            }
        case .sets:
            if Calculation.calculateStrengthSets(of: workout.exercises) > 0 {
                .integerValue(Calculation.calculateStrengthSets(of: workout.exercises))
            } else {
                nil
            }
        case .volume:
            if Calculation.calculateStrengthVolume(of: workout.exercises) > 0 {
                .weightMeasurement(.init(value: Calculation.calculateStrengthVolume(of: workout.exercises), unit: .kilograms))
            } else {
                nil
            }
        }
    }
    
    private func pauseDuration(for workout: any WorkoutProtocol) -> TimeInterval {
        Calculation.calculatePauseDuration(pauses: workout.pauses)
    }
    
    private func activeDuration(for workout: any WorkoutProtocol) -> TimeInterval? {
        Calculation.calculateActiveDuration(startDate: workout.startDate, endDate: workout.endDate, pauses: workout.pauses)
    }
    
    private func averageHeartRate(for workout: any WorkoutProtocol) -> UInt8? {
        Calculation.calculateAverageHeartRate(heartRates: workout.heartRates)
    }
    
    private func maximumHeartRate(for workout: any WorkoutProtocol) -> UInt8? {
        Calculation.calculateMaximumHeartRate(heartRates: workout.heartRates)
    }
    
    private func averageSpeed(for workout: any WorkoutProtocol) -> Measurement<UnitSpeed> {
        Calculation.calculateAverageSpeed(
            distance: workout.distance,
            startDate: workout.startDate,
            endDate: workout.endDate ?? .now,
            pauses: workout.pauses
        )
    }
    
    private func topSpeed(for workout: any WorkoutProtocol) -> Measurement<UnitSpeed>? {
        Calculation.calculateTopSpeed(route: workout.route)
    }
    
    private func energyPerMinute(for workout: any WorkoutProtocol) -> Measurement<UnitEnergy>? {
        Calculation.calculateEnergyPerMinute(
            energy: workout.energy,
            startDate: workout.startDate,
            endDate: workout.endDate,
            pauses: workout.pauses
        )
    }
    
    private func elevation(for workout: any WorkoutProtocol) -> Calculation.ElevationTouple? {
        let sortedRoute = workout.route.sorted(using: KeyPathComparator(\.timestamp))
        return Calculation.calculateElevationData(from: sortedRoute)
    }
    
    public enum ValueRepresentation: Sendable, Hashable, Codable {
        /// Represents the workout type
        case type(WorkoutType)
        /// Represents long distances such as the distance covered during a workout.
        case longDistanceMeasurement(Measurement<UnitLength>)
        /// Represents short distances such as altitude changes.
        case shortDistanceMeasurement(Measurement<UnitLength>)
        /// Represents an integer value such as for repetitions.
        case integerValue(Int)
        /// Represents a date that should be formatted as a date.
        case day(Date)
        /// Represents a date that should be formatted as a time of day.
        case timeOfDay(Date)
        /// Represents a duration that is most likely under one day and should be formatted as hours, minutes and seconds.
        case duration(TimeInterval)
        /// Represents a currently increasing duration that is most likely under one day and should be formatted as hours, minutes and
        /// seconds. The duration displayed should account for the offset.
        case increasingDuration(_ since: Date, _ offset: TimeInterval)
        /// Represents a speed that should be formatted as conventional.
        case speedMeasurement(Measurement<UnitSpeed>)
        /// Represents a speed that should be formatted as a pace (duration / major distance unit)
        case paceMeasurement(Measurement<UnitSpeed>)
        /// Represents energy burned during the workout.
        case energyMeasurement(Measurement<UnitEnergy>)
        /// Represents a heart rate.
        case heartRate(UInt8)
        /// Represents a speed that should be formatted as the duration needed for the provided distance, e.g. the split per 500 m.
        case split(Measurement<UnitSpeed>, distance: Measurement<UnitLength>)
        /// Represents a frequency per minute, such as the stroke rate.
        case ratePerMinute(Double)
        /// Represents a power output.
        case power(Measurement<UnitPower>)
        /// Represents a lifted weight or the volume load of strength training.
        case weightMeasurement(Measurement<UnitMass>)
    }
}
