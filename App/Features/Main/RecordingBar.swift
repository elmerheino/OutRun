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

import OutRunCore
import SwiftUI
import TFRouting

/// The bar at the bottom of the main tabs to start recording a workout or return to the one in progress.
struct RecordingBar: View {
    
    @Environment(WorkoutRecorder.self) private var recorder
    @Environment(Router.self) private var router
    
    var body: some View {
        if recorder.status.isCollectingData {
            WorkoutInProgressButton(
                workoutType: recorder.workoutType,
                distance: recorder.distance,
                duration: recorder.duration,
                action: showRecordingScene
            )
        } else {
            HStack {
                ActionButton("record_workout_action", action: showRecordingScene)
                ActionButton("add", systemImage: "plus", prominent: false, maxWidth: nil, action: showAddWorkoutScene)
                    .labelStyle(.iconOnly)
            }
        }
    }
    
    private func showRecordingScene() {
        router.route(RecordingRoute())
    }
    
    private func showAddWorkoutScene() {
        router.route(WorkoutEditRoute(id: nil))
    }
}
