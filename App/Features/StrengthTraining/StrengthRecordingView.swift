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

import JoesWorkoutAppCore
import SwiftData
import SwiftUI

/// Shown instead of the map while a strength training workout is recorded: the duration, sets, volume, rest since the last set and
/// energy at the top, then the exercises, to which sets are added and marked as done as they are finished, and the buttons to pause
/// and end the workout at the bottom.
struct StrengthRecordingView<Buttons: View>: View {

    @Environment(\.locale) private var locale
    @Environment(JoesWorkoutAppCore.self) private var core
    @Environment(WorkoutRecorder.self) private var recorder
    @Environment(UserPreferences.self) private var userPreferences
    /// The latest finished strength training workouts, whose exercises are offered again.
    @Query private var recentStrengthWorkouts: [Workout]

    private let duration: WorkoutMetric.ValueRepresentation
    private let buttons: () -> Buttons

    private var exercises: Binding<[StrengthExercise]> {
        .init {
            recorder.exercises
        } set: { exercises in
            recorder.updateExercises(exercises)
        }
    }

    /// The sets done so far, as they will be saved when the workout ends.
    private var doneExercises: [StrengthExercise] { recorder.exercises.withoutUnfinishedSets }

    var body: some View {
        Form {
            Section {
                summary
            }
            StrengthExercisesFormSections(
                exercises: exercises,
                previousExercises: recentStrengthWorkouts.flatMap(\.exercises),
                currentBodyweight: core.user?.weight,
                isRecording: true
            )
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            buttons()
                .padding(.horizontal, .large)
                .padding(.vertical, .regular)
                .background { MapOverlayBackground() }
        }
    }

    @ViewBuilder private var summary: some View {
        VStack(alignment: .leading, spacing: .regular) {
            HStack {
                Text(verbatim: WorkoutType.strengthTraining.description)
                    .font(.title2.bold())
                Spacer()
                HStack(spacing: .extraSmall) {
                    Circle().fill(recorder.status.color)
                        .frame(width: 8)
                    Text(recorder.status.description)
                        .font(.footnote.bold())
                        .textCase(.uppercase)
                        .foregroundStyle(.secondary)
                }
            }
            .lineLimit(1)
            WorkoutMetricLabeledContent(verbatim: WorkoutMetric.activeDuration.description, metricValue: duration)
                .labeledContentStyle(.metric(size: .large))
            TimelineView(.periodic(from: .now, by: 1)) { context in
                LazyVGrid(columns: [.init(alignment: .leading), .init(alignment: .leading)], alignment: .leading, spacing: .regular) {
                    restMetric(at: context.date)
                    LabeledContent(WorkoutMetric.sets.description) {
                        Text(Calculation.calculateStrengthSets(of: doneExercises), format: .number)
                    }
                    WorkoutMetricLabeledContent(
                        verbatim: WorkoutMetric.volume.description,
                        metricValue: .weightMeasurement(.init(
                            value: Calculation.calculateStrengthVolume(of: doneExercises.withBodyweight(core.user?.weight)),
                            unit: .kilograms
                        ))
                    )
                    WorkoutMetricLabeledContent(
                        verbatim: WorkoutMetric.energy.description,
                        metricValue: .energyMeasurement(estimatedEnergy(at: context.date))
                    )
                }
            }
            .labeledContentStyle(.metric)
            .monospacedDigit()
        }
        .padding(.vertical, .small)
    }

    /// The time since the last set was marked as done, which is the rest before the next one.
    @ViewBuilder
    private func restMetric(at date: Date) -> some View {
        if let lastCompletionDate = recorder.exercises.lastCompletionDate, recorder.status == .recording {
            WorkoutMetricLabeledContent(
                verbatim: String(localized: "strength_recording_rest"),
                metricValue: .duration(max(lastCompletionDate.distance(to: date), 0))
            )
        } else {
            LabeledContent("strength_recording_rest") {
                Text(verbatim: "–")
            }
        }
    }

    init(duration: WorkoutMetric.ValueRepresentation, @ViewBuilder buttons: @escaping () -> Buttons) {
        self.duration = duration
        self.buttons = buttons
        let strengthTrainingRawType = WorkoutType.strengthTraining.rawValue
        var descriptor = FetchDescriptor<Workout>(
            predicate: #Predicate { $0.rawType == strengthTrainingRawType && $0.endDate != nil },
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        descriptor.fetchLimit = 20
        _recentStrengthWorkouts = Query(descriptor)
    }

    private func estimatedEnergy(at date: Date) -> Measurement<UnitEnergy> {
        let energy = Calculation.calculateBurnedEnergy(
            weight: core.user?.weight,
            distance: 0,
            activeDuration: recorder.duration.timeInterval(for: date),
            workoutType: .strengthTraining,
            exercises: doneExercises
        )
        return .init(value: energy ?? .zero, unit: .joules)
    }
}
