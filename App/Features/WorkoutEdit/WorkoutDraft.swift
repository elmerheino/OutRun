//
// joe's workout app, a modified version of OutRun by Tim Fraedrich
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
import JoesWorkoutAppCore

/// Values to fill in when creating a workout, for example read from a photo of a rowing machine's monitor.
struct WorkoutDraft: Hashable, Sendable {
    var type: WorkoutType
    var startDate: Date
    var endDate: Date
    /// The distance in metres.
    var distance: Double
    var repetitions: Int?
    /// Whether the values were read from a photo and should be checked before saving.
    var isReadFromPhoto: Bool = true
}

extension WorkoutDraft {

    /// An indoor rowing workout with the figures read from the monitor, which ended at `endDate`.
    init(reading: RowingMonitorReading, endingAt endDate: Date) {
        self.init(
            type: .indoorRowing,
            startDate: endDate.addingTimeInterval(-reading.elapsedTime),
            endDate: endDate,
            distance: reading.distance,
            repetitions: reading.estimatedStrokes
        )
    }
    
    /// A strength training workout of an hour that ended at `endDate`, to which the exercises are added in the form.
    static func strengthTraining(endingAt endDate: Date) -> WorkoutDraft {
        WorkoutDraft(
            type: .strengthTraining,
            startDate: endDate.addingTimeInterval(-60 * 60),
            endDate: endDate,
            distance: 0,
            repetitions: nil,
            isReadFromPhoto: false
        )
    }
}
