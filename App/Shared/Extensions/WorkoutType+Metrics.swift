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

extension WorkoutType {
    
    /// The metrics only meaningful for this workout type, shown in a section of their own in the workout details.
    var sportSpecificMetrics: [WorkoutMetric] {
        switch self {
        case .indoorRowing: [.split, .strokeRate, .averagePower, .distancePerStroke]
        case .poolSwimming: [.split, .strokeRate, .distancePerStroke]
        case .downhillSkiing: [.skiRuns, .descent, .topSpeed]
        case .strengthTraining: [.exercises, .sets, .repetitions, .volume]
        case .running, .walking, .cycling, .skating, .hiking, .crossCountrySkiing, .unknown: []
        }
    }
    
    /// The metrics summarising a workout of this type on a card.
    var cardMetrics: [WorkoutMetric] {
        switch self {
        case .strengthTraining: [.activeDuration, .sets, .volume]
        default: [.distance, .activeDuration, .pace]
        }
    }
    
    /// Indicates whether the distance and speed of workouts of this type mean anything, which is not the case for strength training.
    var hasDistance: Bool {
        self != .strengthTraining
    }
}
