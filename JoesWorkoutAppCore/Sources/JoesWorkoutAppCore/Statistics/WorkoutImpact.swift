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

/// An estimation of how strenuous a workout was for the body.
public struct WorkoutImpact: Hashable, Sendable {

    /// The training load of the workout on the scale of Banister's training impulse (TRIMP), where an hour at a moderate effort scores
    /// roughly 100.
    public let load: Int
    /// The training stress score (TSS) of the workout estimated from its metabolic equivalent (MET), where an hour at the threshold
    /// intensity scores 100. See ``Calculation/calculateStressScore(type:averageSpeed:activeDuration:exercises:)``.
    public let stressScore: Int
    /// The average intensity of the workout.
    public let intensity: Intensity
    /// The strain the sport puts on joints and bones.
    public let jointImpact: WorkoutType.JointImpact
    /// How the load was determined.
    public let method: Method

    public enum Method: Sendable {
        /// The load was calculated from the recorded heart rate.
        case heartRate
        /// The load was estimated from the sport, the pace and the active duration.
        case estimation
        /// The load of a strength training workout was estimated from the sets done within the active duration.
        case strengthEstimation

        public var description: String {
            switch self {
            case .heartRate: .init(localized: "workout_impact_method_heart_rate", bundle: .module)
            case .estimation: .init(localized: "workout_impact_method_estimation", bundle: .module)
            case .strengthEstimation: .init(localized: "workout_impact_method_strength_estimation", bundle: .module)
            }
        }
    }

    public enum Intensity: Int, CaseIterable, Comparable, Sendable {
        case recovery
        case light
        case moderate
        case hard
        case veryHard

        /// Classifies the load per active minute.
        init(loadPerMinute: Double) {
            self = switch loadPerMinute {
            case ..<0.5: .recovery
            case ..<1.0: .light
            case ..<2.0: .moderate
            case ..<2.8: .hard
            default: .veryHard
            }
        }

        public var description: String {
            switch self {
            case .recovery: .init(localized: "workout_impact_intensity_recovery", bundle: .module)
            case .light: .init(localized: "workout_impact_intensity_light", bundle: .module)
            case .moderate: .init(localized: "workout_impact_intensity_moderate", bundle: .module)
            case .hard: .init(localized: "workout_impact_intensity_hard", bundle: .module)
            case .veryHard: .init(localized: "workout_impact_intensity_very_hard", bundle: .module)
            }
        }

        public static func < (lhs: Intensity, rhs: Intensity) -> Bool {
            lhs.rawValue < rhs.rawValue
        }
    }
}

extension Calculation {

    /// The heart rate at rest assumed for the heart rate reserve, as it is not recorded.
    static let assumedRestingHeartRate: Double = 60
    /// The maximum heart rate assumed if the age of the user is not known.
    static let assumedMaximumHeartRate: Double = 190
    /// The factor relating the load per minute to the metabolic equivalent above rest in the estimation, chosen so that both methods
    /// result in a similar load for the same workout.
    static let loadPerMETMinute: Double = 0.22
    /// The share of the active duration that has to be covered by heart rate samples to calculate the load from them.
    static let minimumHeartRateCoverage: Double = 0.5
    /// The longest gap between two heart rate samples still considered continuous.
    static let maximumHeartRateSampleGap: TimeInterval = 60
    /// The metabolic equivalent assumed to be sustainable for about an hour, which is the threshold of the training stress score. It
    /// corresponds to running at about 11 km/h, a typical threshold of a recreational athlete.
    public static let assumedThresholdMET: Double = 11

    /// Estimates the impact of a workout. If enough heart rate samples were recorded, the load is calculated as Banister's training
    /// impulse (TRIMP); otherwise it is estimated from the metabolic equivalent of the sport at the average speed of the workout.
    /// - parameter user: Used to determine the maximum heart rate from the age and the weighting of the heart rate from the sex. Defaults
    ///   are used if no user is provided.
    /// - returns: The impact or `nil` if the workout has no active duration yet.
    public static func calculateImpact(for workout: any WorkoutProtocol, user: (any UserProtocol)? = nil) -> WorkoutImpact? {
        let pauses: [any WorkoutPauseProtocol] = workout.pauses.sorted(using: KeyPathComparator(\.startDate))
        guard let activeDuration = calculateActiveDuration(startDate: workout.startDate, endDate: workout.endDate, pauses: pauses),
              activeDuration > 0
        else { return nil }
        let activeMinutes = activeDuration / 60
        let averageSpeed = workout.distance > 0 ? workout.distance / activeDuration : nil
        let load: Double
        let method: WorkoutImpact.Method
        if let heartRateLoad = calculateHeartRateLoad(
            heartRates: workout.heartRates,
            pauses: pauses,
            activeDuration: activeDuration,
            maximumHeartRate: maximumHeartRate(for: user, on: workout.startDate),
            sex: user?.sex
        ) {
            load = heartRateLoad
            method = .heartRate
        } else {
            let met = estimateMET(
                type: workout.type,
                averageSpeed: averageSpeed,
                activeDuration: activeDuration,
                exercises: workout.exercises
            )
            load = max(met - 1, 0) * activeMinutes * loadPerMETMinute
            method = workout.type == .strengthTraining ? .strengthEstimation : .estimation
        }
        return WorkoutImpact(
            load: Int(load.rounded()),
            stressScore: Int(calculateStressScore(
                type: workout.type,
                averageSpeed: averageSpeed,
                activeDuration: activeDuration,
                exercises: workout.exercises
            ).rounded()),
            intensity: .init(loadPerMinute: load / activeMinutes),
            jointImpact: workout.type.jointImpact,
            method: method
        )
    }

    /// Estimates the training stress score (TSS) of a workout from its metabolic equivalent (MET).
    ///
    /// The training stress score by Coggan weighs the duration with the square of the intensity factor, the intensity relative to the
    /// threshold that can be sustained for about an hour: `TSS = hours × IF² × 100`. As neither power nor a threshold is known, the
    /// intensity factor is taken as the MET of the sport at the average speed relative to ``assumedThresholdMET``.
    /// - parameter averageSpeed: The average speed while active in metres per second, if known.
    /// - parameter activeDuration: The duration without pauses in seconds.
    /// - parameter exercises: The exercises of a strength training workout, whose sets determine its intensity.
    public static func calculateStressScore(
        type: WorkoutType,
        averageSpeed: Double?,
        activeDuration: TimeInterval,
        exercises: [StrengthExercise] = []
    ) -> Double {
        guard activeDuration > 0 else { return 0 }
        let met = estimateMET(type: type, averageSpeed: averageSpeed, activeDuration: activeDuration, exercises: exercises)
        let intensityFactor = met / assumedThresholdMET
        return activeDuration / 3600 * intensityFactor * intensityFactor * 100
    }
    
    /// Estimates the training stress score (TSS) of a workout from its metabolic equivalent (MET), without reading its samples.
    /// - returns: The score or `nil` if the workout has no active duration yet.
    public static func calculateStressScore(for workout: any WorkoutProtocol) -> Double? {
        let pauses: [any WorkoutPauseProtocol] = workout.pauses
        guard let activeDuration = calculateActiveDuration(startDate: workout.startDate, endDate: workout.endDate, pauses: pauses),
              activeDuration > 0
        else { return nil }
        let averageSpeed = workout.distance > 0 ? workout.distance / activeDuration : nil
        return calculateStressScore(
            type: workout.type,
            averageSpeed: averageSpeed,
            activeDuration: activeDuration,
            exercises: workout.exercises
        )
    }

    /// Estimates the maximum heart rate with the formula by Tanaka et al. (208 - 0.7 * age).
    static func maximumHeartRate(for user: (any UserProtocol)?, on date: Date) -> Double {
        guard let birthday = try? user?.birthday?.date(),
              let age = Calendar.current.dateComponents([.year], from: birthday, to: date).year,
              (10...100).contains(age)
        else { return assumedMaximumHeartRate }
        return 208 - 0.7 * Double(age)
    }

    /// Calculates Banister's training impulse (TRIMP) from heart rate samples recorded while active.
    /// - returns: The load or `nil` if the heart rate samples do not cover enough of the active duration.
    static func calculateHeartRateLoad(
        heartRates: [any WorkoutHeartRateDataSampleProtocol],
        pauses: [any WorkoutPauseProtocol],
        activeDuration: TimeInterval,
        maximumHeartRate: Double,
        restingHeartRate: Double = assumedRestingHeartRate,
        sex: Sex?
    ) -> Double? {
        guard heartRates.count > 1, maximumHeartRate > restingHeartRate else { return nil }
        let (factor, exponent): (Double, Double) = sex == .female ? (0.86, 1.67) : (0.64, 1.92)
        let sortedHeartRates = heartRates.sorted(using: KeyPathComparator(\.timestamp))
        let sections = calculateSectionedSamples(from: sortedHeartRates, timestampKeyPath: \.timestamp, pauses: pauses)
        var load: Double = 0
        var coveredDuration: TimeInterval = 0
        for (active, samples) in sections where active {
            for (sample, nextSample) in zip(samples, samples.dropFirst()) {
                let duration = sample.timestamp.distance(to: nextSample.timestamp)
                guard duration > 0, duration <= maximumHeartRateSampleGap else { continue }
                let heartRate = (Double(sample.heartRate) + Double(nextSample.heartRate)) / 2
                let reserve = min(max((heartRate - restingHeartRate) / (maximumHeartRate - restingHeartRate), 0), 1)
                load += duration / 60 * reserve * factor * exp(exponent * reserve)
                coveredDuration += duration
            }
        }
        guard coveredDuration >= activeDuration * minimumHeartRateCoverage else { return nil }
        // extrapolating the load to the uncovered part of the active duration
        return load * activeDuration / coveredDuration
    }
}
