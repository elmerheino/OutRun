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
import HealthKit

public enum WorkoutType: CaseIterable, Codable, CustomDebugStringConvertible, CustomStringConvertible, Hashable, RawRepresentable, Sendable {
    
    case running
    case walking
    case cycling
    case skating
    case hiking
    case downhillSkiing
    case crossCountrySkiing
    case indoorRowing
    case poolSwimming
    case strengthTraining
    case unknown(rawValue: String)
    
    public static var allCases: [WorkoutType] {
        [.running, .walking, .cycling, .skating, .hiking, .downhillSkiing, .crossCountrySkiing, .indoorRowing, .poolSwimming, .strengthTraining]
    }
    
    public init(rawValue: String) {
        self = switch rawValue {
        case "running": .running
        case "walking": .walking
        case "cycling": .cycling
        case "skating": .skating
        case "hiking": .hiking
        case "downhill_skiing": .downhillSkiing
        case "cross_country_skiing": .crossCountrySkiing
        case "indoor_rowing": .indoorRowing
        case "pool_swimming": .poolSwimming
        case "strength_training": .strengthTraining
        default: .unknown(rawValue: rawValue)
        }
    }
    
    /// Initializes from the integer raw values used by the legacy joe's workout app data models.
    public init(legacyRawValue: Int) {
        self = switch legacyRawValue {
        case 0: .running
        case 1: .walking
        case 2: .cycling
        case 3: .skating
        case 4: .hiking
        default: .unknown(rawValue: "unknown_\(legacyRawValue)")
        }
    }
    
    public init?(hkType: HKWorkoutActivityType) {
        switch hkType {
        case .running: self = .running
        case .walking: self = .walking
        case .cycling: self = .cycling
        case .skatingSports: self = .skating
        case .hiking: self = .hiking
        case .downhillSkiing: self = .downhillSkiing
        case .crossCountrySkiing: self = .crossCountrySkiing
        case .rowing: self = .indoorRowing
        case .swimming: self = .poolSwimming
        case .traditionalStrengthTraining, .functionalStrengthTraining: self = .strengthTraining
        default: return nil
        }
    }
    
    public var rawValue: String {
        switch self {
        case .running: "running"
        case .walking: "walking"
        case .cycling: "cycling"
        case .skating: "skating"
        case .hiking: "hiking"
        case .downhillSkiing: "downhill_skiing"
        case .crossCountrySkiing: "cross_country_skiing"
        case .indoorRowing: "indoor_rowing"
        case .poolSwimming: "pool_swimming"
        case .strengthTraining: "strength_training"
        case .unknown(let rawValue): rawValue
        }
    }
    
    public var description: String {
        switch self {
        case .running: .init(localized: "workout_type_running", bundle: .module)
        case .walking: .init(localized: "workout_type_walking", bundle: .module)
        case .cycling: .init(localized: "workout_type_cycling", bundle: .module)
        case .skating: .init(localized: "workout_type_skating", bundle: .module)
        case .hiking: .init(localized: "workout_type_hiking", bundle: .module)
        case .downhillSkiing: .init(localized: "workout_type_downhill_skiing", bundle: .module)
        case .crossCountrySkiing: .init(localized: "workout_type_cross_country_skiing", bundle: .module)
        case .indoorRowing: .init(localized: "workout_type_indoor_rowing", bundle: .module)
        case .poolSwimming: .init(localized: "workout_type_pool_swimming", bundle: .module)
        case .strengthTraining: .init(localized: "workout_type_strength_training", bundle: .module)
        case .unknown: .init(localized: "workout_type_unknown", bundle: .module)
        }
    }
    
    public var debugDescription: String {
        switch self {
        case .running: "WorkoutType.running"
        case .walking: "WorkoutType.walking"
        case .cycling: "WorkoutType.cycling"
        case .skating: "WorkoutType.skating"
        case .hiking: "WorkoutType.hiking"
        case .downhillSkiing: "WorkoutType.downhillSkiing"
        case .crossCountrySkiing: "WorkoutType.crossCountrySkiing"
        case .indoorRowing: "WorkoutType.indoorRowing"
        case .poolSwimming: "WorkoutType.poolSwimming"
        case .strengthTraining: "WorkoutType.strengthTraining"
        case .unknown(let rawValue): "WorkoutType.unknown(\(rawValue))"
        }
    }
    
    // TODO: Revisit values
    /// - note: Only used by the distance based energy estimation, see ``usesDurationBasedEnergy``.
    public var METSpeedMultiplier: Double {
        switch self {
        case .running: 1.035
        case .walking, .hiking: 0.655
        case .cycling: 0.450
        case .skating: 0.560
        case .downhillSkiing, .crossCountrySkiing, .indoorRowing, .poolSwimming, .strengthTraining, .unknown: 0
        }
    }
    
    public var healthKitType: HKWorkoutActivityType {
        switch self {
        case .running: .running
        case .walking: .walking
        case .cycling: .cycling
        case .skating: .skatingSports
        case .hiking: .hiking
        case .downhillSkiing: .downhillSkiing
        case .crossCountrySkiing: .crossCountrySkiing
        case .indoorRowing: .rowing
        case .poolSwimming: .swimming
        case .strengthTraining: .traditionalStrengthTraining
        case .unknown: .other
        }
    }
    
    var healthKitDistanceType: HealthSyncService.SupportedHealthKitType? {
        switch self {
        case .running, .walking, .hiking: .sampleDistanceWalkingRunning
        case .cycling: .sampleDistanceCycling
        case .skating: .sampleDistanceSkatingSports
        case .downhillSkiing: .sampleDistanceDownhillSnowSports
        case .crossCountrySkiing: .sampleDistanceCrossCountrySkiing
        case .indoorRowing: .sampleDistanceRowing
        case .poolSwimming: .sampleDistanceSwimming
        default: nil
        }
    }
    
    var healthKitRepetitionsType: HealthSyncService.SupportedHealthKitType? {
        switch self {
        case .running, .walking, .hiking: .sampleStepCount
        case .poolSwimming: .sampleSwimmingStrokeCount
        default: nil
        }
    }
    
    public var supportsAutomaticPause: Bool {
        automaticPauseThresholds != nil
    }
    
    public var automaticPauseThresholds: (pauseThreshold: Double, resumeThreshold: Double)? {
        let kilometersPerHour = Calculation.calculateBaseSpeedUnitValue(kilometersPerHour:)
        return switch self {
        case .running: (kilometersPerHour(4), kilometersPerHour(5))
        case .walking: (kilometersPerHour(1.5), kilometersPerHour(2))
        case .cycling: (kilometersPerHour(9), kilometersPerHour(12))
        case .crossCountrySkiing: (kilometersPerHour(2.5), kilometersPerHour(3.5))
        // lift rides and indoor workouts can not be told apart from activity by the speed alone
        case .hiking, .skating, .downhillSkiing, .indoorRowing, .poolSwimming, .strengthTraining, .unknown: nil
        }
    }
    
    // MARK: Sport specific behaviour
    
    /// Indicates whether the workout takes place indoors, e.g. on a machine or in a pool, where no meaningful route can be recorded.
    /// Locations are therefore ignored while recording and the distance has to be entered afterwards.
    public var isIndoor: Bool {
        switch self {
        case .indoorRowing, .poolSwimming, .strengthTraining: true
        case .running, .walking, .cycling, .skating, .hiking, .downhillSkiing, .crossCountrySkiing, .unknown: false
        }
    }
    
    /// Indicates whether the steps counted by the device while recording are stored as the repetitions of the workout.
    public var countsSteps: Bool {
        switch self {
        case .running, .walking, .cycling, .skating, .hiking, .unknown: true
        case .downhillSkiing, .crossCountrySkiing, .indoorRowing, .poolSwimming, .strengthTraining: false
        }
    }
    
    /// The kind of movement counted by the repetitions of the workout.
    public var repetitionKind: RepetitionKind {
        switch self {
        case .cycling: .cycleStrokes
        case .indoorRowing, .poolSwimming: .strokes
        case .strengthTraining: .lifts
        case .running, .walking, .skating, .hiking, .downhillSkiing, .crossCountrySkiing, .unknown: .steps
        }
    }
    
    /// Indicates whether the current speed is more meaningful than the current pace for the workout type.
    public var prefersSpeed: Bool {
        switch self {
        case .cycling, .skating, .downhillSkiing: true
        case .running, .walking, .hiking, .crossCountrySkiing, .indoorRowing, .poolSwimming, .strengthTraining, .unknown: false
        }
    }
    
    /// Indicates whether a pace chart should be offered for workouts of this type.
    public var showsPaceChart: Bool {
        self == .running
    }
    
    /// The distance the pace of the workout type is conventionally expressed for instead of the users distance unit, e.g. 500 m for
    /// rowing, `nil` if the users distance unit is used.
    public var splitDistance: Measurement<UnitLength>? {
        switch self {
        case .indoorRowing: .init(value: 500, unit: .meters)
        case .poolSwimming: .init(value: 100, unit: .meters)
        case .running, .walking, .cycling, .skating, .hiking, .downhillSkiing, .crossCountrySkiing, .strengthTraining, .unknown: nil
        }
    }
    
    /// Indicates whether the energy is estimated from the active duration instead of the distance, as the distance of these workouts says
    /// little about the effort (e.g. lift rides while skiing) or is only known after the workout (indoor workouts).
    public var usesDurationBasedEnergy: Bool {
        switch self {
        case .downhillSkiing, .crossCountrySkiing, .indoorRowing, .poolSwimming, .strengthTraining: true
        case .running, .walking, .cycling, .skating, .hiking, .unknown: false
        }
    }
    
    /// The strain the activity typically puts on joints and bones, independent of how hard the workout was.
    public var jointImpact: JointImpact {
        switch self {
        case .running: .high
        case .hiking, .skating, .downhillSkiing, .strengthTraining: .moderate
        case .walking, .cycling, .crossCountrySkiing, .indoorRowing, .poolSwimming: .low
        case .unknown: .moderate
        }
    }
    
    /// Estimates the metabolic equivalent of task (MET) of the workout type at the given average speed, based on the values of the
    /// Compendium of Physical Activities.
    /// - parameter averageSpeed: The average speed in metres per second while active, `nil` or zero if unknown.
    public func estimatedMET(averageSpeed: Double?) -> Double {
        let speed = averageSpeed.flatMap { $0.isFinite && $0 > 0 ? $0 : nil }
        let kilometersPerHour = speed.map { $0 * 3.6 }
        switch self {
        case .running:
            // roughly 1 MET per km/h, e.g. 9.8 at 10 km/h and 11.8 at 12 km/h
            return kilometersPerHour.map { min(max($0, 6), 19) } ?? 9.8
        case .walking:
            return kilometersPerHour.map { min(max(0.7 * $0, 2.5), 7) } ?? 3.5
        case .hiking:
            return 6.0
        case .cycling:
            return kilometersPerHour.map { min(max(0.45 * $0, 4), 14) } ?? 7.5
        case .skating:
            return kilometersPerHour.map { min(max(0.45 * $0, 5), 12) } ?? 7.5
        case .downhillSkiing:
            return 5.3
        case .crossCountrySkiing:
            return kilometersPerHour.map { min(max(0.9 * $0, 6.8), 15) } ?? 9.0
        case .indoorRowing:
            // the power is derived from the pace like rowing machines do: watts = 2.8 / (seconds per metre)³
            guard let speed else { return 7.0 }
            let watts = 2.8 * pow(speed, 3)
            return min(max(0.055 * watts + 1.5, 3.5), 14)
        case .poolSwimming:
            // freestyle: slow (below 40 m/min) 5.8, moderate 8.3, fast (above 70 m/min) 9.8
            guard let metresPerMinute = speed.map({ $0 * 60 }) else { return 7.0 }
            return switch metresPerMinute {
            case ..<40: 5.8
            case 40..<70: 5.8 + (metresPerMinute - 40) / 30 * 4
            default: 9.8
            }
        case .strengthTraining:
            // the speed says nothing about strength training, see Calculation.estimateStrengthTrainingMET(exercises:activeDuration:)
            return Calculation.defaultStrengthTrainingMET
        case .unknown:
            return 5.0
        }
    }
    
    // MARK: Types
    
    public enum RepetitionKind: Sendable {
        case steps
        case cycleStrokes
        case strokes
        /// The repetitions of all sets of a strength training workout.
        case lifts
    }
    
    public enum JointImpact: Int, Comparable, Sendable {
        case low
        case moderate
        case high
        
        public var description: String {
            switch self {
            case .low: .init(localized: "joint_impact_low", bundle: .module)
            case .moderate: .init(localized: "joint_impact_moderate", bundle: .module)
            case .high: .init(localized: "joint_impact_high", bundle: .module)
            }
        }
        
        public static func < (lhs: JointImpact, rhs: JointImpact) -> Bool {
            lhs.rawValue < rhs.rawValue
        }
    }
}
