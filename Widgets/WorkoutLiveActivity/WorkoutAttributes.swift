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

import ActivityKit
import Foundation
import JoesWorkoutAppCore

public struct WorkoutAttributes: ActivityAttributes {

    public struct ContentState: Codable, Hashable, Sendable {
        public var type: WorkoutType
        public var isPaused: Bool
        public var duration: DynamicTimeInterval
        public var distance: Measurement<UnitLength>
        /// The preferences of the user recording the workout, used to display metrics in the preferred units.
        public var preferences: RawPreferences
        /// The progress of a strength training workout, shown instead of the distance; `nil` for other workouts.
        public var strengthTraining: StrengthTrainingState?

        public init(
            type: WorkoutType,
            isPaused: Bool,
            duration: DynamicTimeInterval,
            distance: Measurement<UnitLength>,
            preferences: RawPreferences,
            strengthTraining: StrengthTrainingState? = nil
        ) {
            self.type = type
            self.isPaused = isPaused
            self.duration = duration
            self.distance = distance
            self.preferences = preferences
            self.strengthTraining = strengthTraining
        }
    }

    /// The progress of a strength training workout, formatted by the app as the widget does not know the exercises.
    public struct StrengthTrainingState: Codable, Hashable, Sendable {
        /// The number of sets marked as done.
        public var completedSets: Int
        /// When the last set was marked as done, which is when the rest before the next set started; `nil` before the first set is
        /// done and while the workout is paused.
        public var restStartDate: Date?
        /// The name of the exercise of the next set to do, `nil` if every set is done.
        public var nextExerciseName: String?
        /// The next set to do, e.g. "8 × 60 kg", `nil` if every set is done.
        public var nextSetDescription: String?

        public init(completedSets: Int, restStartDate: Date?, nextExerciseName: String?, nextSetDescription: String?) {
            self.completedSets = completedSets
            self.restStartDate = restStartDate
            self.nextExerciseName = nextExerciseName
            self.nextSetDescription = nextSetDescription
        }

        /// Whether there is a set that can be marked as done from the live activity.
        public var hasNextSet: Bool { nextSetDescription != nil }
    }

    public init() {}
}
