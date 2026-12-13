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

import AppIntents
import JoesWorkoutAppCore
import SwiftUI
import WidgetKit

/// The time since the last set was marked as done, counting up; a dash before the first set and while paused.
struct WorkoutLiveActivityRestTimer: View {

    let state: WorkoutAttributes.StrengthTrainingState

    var body: some View {
        if let restStartDate = state.restStartDate {
            // A timer text has no ideal width of its own and takes all the width it is offered, which pushed everything else out of
            // the live activity once a set was done. It is sized like a typical rest instead, longer ones are scaled down.
            Text(verbatim: "00:00")
                .hidden()
                .overlay(alignment: .leading) {
                    Text(restStartDate, style: .timer)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
        } else {
            Text(verbatim: "–")
        }
    }
}

/// The rest timer with its label and the number of sets done, shown instead of the distance during strength training.
struct WorkoutLiveActivityStrengthMetrics: View {

    let state: WorkoutAttributes.StrengthTrainingState

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 16) {
            VStack(alignment: .leading, spacing: 0) {
                Text("live_activity_rest")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                WorkoutLiveActivityRestTimer(state: state)
                    .font(.title.weight(.bold))
            }
            VStack(alignment: .leading, spacing: 0) {
                Text("live_activity_sets")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Text(state.completedSets, format: .number)
                    .font(.title.weight(.bold))
            }
        }
        .monospacedDigit()
        .lineLimit(1)
    }
}

/// The next set to do, e.g. "Next: Bench Press, 8 × 60 kg", or that every set is done.
struct WorkoutLiveActivityNextSetText: View {

    let state: WorkoutAttributes.StrengthTrainingState

    var body: some View {
        Group {
            if let exercise = state.nextExerciseName, let set = state.nextSetDescription {
                Text("live_activity_next_\(exercise)_\(set)")
            } else {
                Text("live_activity_all_sets_done")
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
    }
}

/// Marks the next set as done, which restarts the rest timer. Hidden when there is no set left to do or the workout is paused.
struct WorkoutLiveActivityCompleteSetButton: View {

    let state: WorkoutAttributes.StrengthTrainingState
    let isPaused: Bool

    var body: some View {
        if state.hasNextSet && !isPaused {
            Button(intent: CompleteStrengthSetIntent()) {
                Label("live_activity_complete_set", systemImage: "checkmark")
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .tint(.accent)
        }
    }
}

/// The strength training part of the live activity: rest, sets and the button on top, the next set below.
struct WorkoutLiveActivityStrengthContent: View {

    let state: WorkoutAttributes.StrengthTrainingState
    let isPaused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center) {
                WorkoutLiveActivityStrengthMetrics(state: state)
                Spacer(minLength: 8)
                WorkoutLiveActivityCompleteSetButton(state: state, isPaused: isPaused)
            }
            WorkoutLiveActivityNextSetText(state: state)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }
}
