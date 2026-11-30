//
//  Workout.swift
//
//  OutRun
//  Copyright (C) 2020 Tim Fraedrich <timfraedrich@icloud.com>
//
//  This program is free software: you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation, either version 3 of the License, or
//  (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with this program.  If not, see <http://www.gnu.org/licenses/>.
//

import Foundation
import CoreLocation
import HealthKit
import CoreStore

public typealias Workout = OutRunV4.Workout

public extension Workout {
    
    var hasRouteData: Bool {
        return !self.routeData.isEmpty
    }
    
    var hasHeartRateData: Bool {
        return !self.heartRates.isEmpty
    }
    
    enum WorkoutType: CaseIterable, CustomStringConvertible, CustomDebugStringConvertible, RawRepresentable, ImportableAttributeType, Codable {
        
        case running, walking, cycling, skating, hiking, crossCountrySkiing, unknown
        
        public init(rawValue: Int) {
            switch rawValue {
            case 0:
                self = .running
            case 1:
                self = .walking
            case 2:
                self = .cycling
            case 3:
                self = .skating
            case 4:
                self = .hiking
            case 5:
                self = .crossCountrySkiing
            default:
                self = .unknown
            }
        }
        
        public init?(hkType: HKWorkoutActivityType) {
            switch hkType {
            case .running:
                self = .running
            case .walking:
                self = .walking
            case .cycling:
                self = .cycling
            case .skatingSports:
                self = .skating
            case .hiking:
                self = .hiking
            case .crossCountrySkiing:
                self = .crossCountrySkiing
            default:
                return nil
            }
        }
        
        public var rawValue: Int {
            switch self {
            case .running:
                return 0
            case .walking:
                return 1
            case .cycling:
                return 2
            case .skating:
                return 3
            case .hiking:
                return 4
            case .crossCountrySkiing:
                return 5
            case .unknown:
                return -1
            }
        }
        
        public var description: String {
            switch self {
            case .running:
                return LS["Workout.Type.Running"]
            case .walking:
                return LS["Workout.Type.Walking"]
            case .cycling:
                return LS["Workout.Type.Cycling"]
            case .skating:
                return LS["Workout.Type.Skating"]
            case .hiking:
                return LS["Workout.Type.Hiking"]
            case .crossCountrySkiing:
                return LS["Workout.Type.CrossCountrySkiing"]
            case .unknown:
                return LS["Workout.Type.Unknown"]
            }
        }
        
        public var debugDescription: String {
            switch self {
            case .running:
                return "Running"
            case .walking:
                return "Walking"
            case .cycling:
                return "Cycling"
            case .skating:
                return "Skating"
            case .hiking:
                return "Hiking"
            case .crossCountrySkiing:
                return "CrossCountrySkiing"
            case .unknown:
                return "Unknown"
            }
        }
        
        public var METSpeedMultiplier: Double {
            switch self {
            case .running:
                return 1.035
            case .walking, .hiking:
                return 0.655
            case .cycling:
                return 0.450
            case .skating, .crossCountrySkiing:
                return 0.560
            case .unknown:
                return 0
            }
        }
        
        public var healthKitType: HKWorkoutActivityType {
            switch self {
            case .running:
                return .running
            case .walking:
                return .walking
            case .cycling:
                return .cycling
            case .skating:
                return .skatingSports
            case .hiking:
                return .hiking
            case .crossCountrySkiing:
                return .crossCountrySkiing
            case .unknown:
                return .other
            }
        }
        
        /// The workout types a user can choose to record or enter, in display order.
        public static var selectableCases: [WorkoutType] {
            [.running, .walking, .hiking, .cycling, .skating, .crossCountrySkiing]
        }
        
        /// The name of an SF Symbol representing the workout type.
        public var systemImageName: String {
            switch self {
            case .running:
                return "figure.run"
            case .walking:
                return "figure.walk"
            case .cycling:
                return "figure.outdoor.cycle"
            case .skating:
                return "figure.skating"
            case .hiking:
                return "figure.hiking"
            case .crossCountrySkiing:
                return "figure.skiing.crosscountry"
            case .unknown:
                return "questionmark.circle"
            }
        }
        
        public var healthKitDistanceType: HKQuantityType? {
            switch self {
            case .running, .walking, .hiking:
                return HealthStoreManager.HealthType.DistanceWalkingRunning
            case .cycling:
                return HealthStoreManager.HealthType.DistanceCycling
            default:
                return nil
            }
        }
        
    }
    
}

// MARK: - CustomStringConvertible

extension Workout: CustomStringConvertible {
    
    public var description: String {
        
        var desc = "Workout("
        
        if let uuid = uuid {
            desc += "uuid: \(uuid), "
        }
        
        desc += "type: \(workoutType.debugDescription), start: \(startDate), end: \(endDate), distance: \(distance) m, activeDuration: \(activeDuration) s, pauseDuration: \(pauseDuration) s, pauses: \(pauses.count), events: \(events.count), heartRates: \(heartRates.count)"
        
        if let energy = burnedEnergy {
            desc += " burnedEnergy: \(energy) kcal"
        }
        
        return desc + ")"
    }
}

// MARK: - ORWorkoutInterface

extension Workout: ORWorkoutInterface {
    
    public var uuid: UUID? { threadSafeSyncReturn(for: self) { self._uuid.value } }
    public var workoutType: Workout.WorkoutType { threadSafeSyncReturn(for: self) { self._workoutType.value } }
    public var distance: Double { threadSafeSyncReturn(for: self) { self._distance.value } }
    public var steps: Int? { threadSafeSyncReturn(for: self) { self._steps.value } }
    public var startDate: Date { threadSafeSyncReturn(for: self) { self._startDate.value } }
    public var endDate: Date { threadSafeSyncReturn(for: self) { self._endDate.value } }
    public var burnedEnergy: Double? { threadSafeSyncReturn(for: self) { self._burnedEnergy.value } }
    public var isRace: Bool { threadSafeSyncReturn(for: self) { self._isRace.value } }
    public var comment: String? { threadSafeSyncReturn(for: self) { self._comment.value } }
    public var isUserModified: Bool { threadSafeSyncReturn(for: self) { self._isUserModified.value } }
    public var healthKitUUID: UUID? { threadSafeSyncReturn(for: self) { self._healthKitUUID.value } }
    public var finishedRecording: Bool { threadSafeSyncReturn(for: self) { self._finishedRecording.value } }
    public var ascend: Double { threadSafeSyncReturn(for: self) { self._ascend.value } }
    public var descend: Double { threadSafeSyncReturn(for: self) { self._descend.value } }
    public var activeDuration: Double { threadSafeSyncReturn(for: self) { self._activeDuration.value } }
    public var pauseDuration: Double { threadSafeSyncReturn(for: self) { self._pauseDuration.value } }
    public var dayIdentifier: String { threadSafeSyncReturn(for: self) { self._dayIdentifier.value } }
    public var heartRates: [ORWorkoutHeartRateDataSampleInterface] { threadSafeSyncReturn(for: self) { self._heartRates.value } }
    public var routeData: [ORWorkoutRouteDataSampleInterface] { threadSafeSyncReturn(for: self) { self._routeData.value } }
    public var pauses: [ORWorkoutPauseInterface] { threadSafeSyncReturn(for: self) { self._pauses.value } }
    public var workoutEvents: [ORWorkoutEventInterface] { threadSafeSyncReturn(for: self) { self._workoutEvents.value } }
    public var events: [OREventInterface] { threadSafeSyncReturn(for: self) { Array(self._events.value) } }
    
}

// MARK: - TempValueConvertible

extension Workout: TempValueConvertible {
    
    public var asTemp: TempWorkout {
        return TempWorkout(
            uuid: uuid,
            workoutType: workoutType,
            distance: distance,
            steps: steps,
            startDate: startDate,
            endDate: endDate,
            burnedEnergy: burnedEnergy,
            isRace: isRace,
            comment: comment,
            isUserModified: isUserModified,
            healthKitUUID: healthKitUUID,
            finishedRecording: finishedRecording,
            ascend: ascend,
            descend: descend,
            activeDuration: activeDuration,
            pauseDuration: pauseDuration,
            dayIdentifier: dayIdentifier,
            heartRates: threadSafeSyncReturn(for: self) { self._heartRates.value }.map { $0.asTemp },
            routeData: threadSafeSyncReturn(for: self) { self._routeData.value }.map { $0.asTemp },
            pauses: threadSafeSyncReturn(for: self) { self._pauses.value }.map { $0.asTemp },
            workoutEvents: threadSafeSyncReturn(for: self) { self._workoutEvents.value }.map { $0.asTemp }
        )
    }
    
}
