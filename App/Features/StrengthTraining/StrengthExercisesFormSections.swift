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
import SwiftUI

/// The sections of the workout form to enter the exercises of a strength training workout, one section per exercise with a row per set,
/// followed by a section to add another exercise.
struct StrengthExercisesFormSections: View {

    @Environment(\.locale) private var locale
    @Environment(UserPreferences.self) private var userPreferences
    @State private var isPickerPresented: Bool = false
    @Binding private var exercises: [StrengthExercise]

    /// Exercises of earlier workouts, latest first, used to fill in the sets of an exercise added again.
    private let previousExercises: [StrengthExercise]
    /// The body weight of the user from their profile in kilograms, used for bodyweight exercises that have none stored yet.
    private let currentBodyweight: Double?
    /// Whether the workout is being recorded, so that each set can be marked as done when it is finished.
    private let isRecording: Bool

    private var weightUnit: UnitMass { userPreferences.safeLiftingWeightUnit(for: locale) }

    /// The exercises the user named in earlier workouts, each once.
    private var customExercises: [StrengthExerciseType] {
        var seen = Set<StrengthExerciseType>()
        return previousExercises.map(\.type).filter { type in
            guard case .custom = type else { return false }
            return seen.insert(type).inserted
        }
    }

    var body: some View {
        ForEach($exercises) { $exercise in
            exerciseSection(for: $exercise)
        }
        Section {
            Button("strength_exercise_add", systemImage: "plus") {
                isPickerPresented = true
            }
        } footer: {
            if isRecording {
                Text("strength_recording_footer")
            } else if exercises.isEmpty {
                Text("strength_exercise_add_footer")
            }
        }
        .sheet(isPresented: $isPickerPresented) {
            StrengthExercisePicker(customExercises: customExercises, onSelect: addExercise)
        }
    }

    @ViewBuilder
    private func exerciseSection(for exercise: Binding<StrengthExercise>) -> some View {
        let id = exercise.wrappedValue.id
        Section {
            ForEach(exercise.sets) { $set in
                setRow(
                    for: $set,
                    number: (exercise.wrappedValue.sets.firstIndex { $0.id == set.id } ?? 0) + 1,
                    isBodyweight: exercise.wrappedValue.type.isBodyweight
                )
                .listRowBackground(isRecording && set.completionDate != nil ? Color.green.opacity(0.15) : nil)
            }
            .onDelete { offsets in
                exercise.wrappedValue.sets.remove(atOffsets: offsets)
            }
            Button("strength_set_add", systemImage: "plus") {
                addSet(to: exercise)
            }
        } header: {
            HStack {
                Text(verbatim: exercise.wrappedValue.type.description)
                Spacer()
                Menu {
                    Button("strength_exercise_move_up", systemImage: "arrow.up") { move(exerciseWith: id, by: -1) }
                        .disabled(exercises.first?.id == id)
                    Button("strength_exercise_move_down", systemImage: "arrow.down") { move(exerciseWith: id, by: 1) }
                        .disabled(exercises.last?.id == id)
                    Button("strength_exercise_delete", systemImage: "trash", role: .destructive) {
                        exercises.removeAll { $0.id == id }
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .imageScale(.large)
                }
                .textCase(nil)
            }
        } footer: {
            if exercise.wrappedValue.type.isBodyweight {
                bodyweightFooter(for: exercise.wrappedValue)
            }
        }
    }
    
    /// Explains that the weight of a set of a bodyweight exercise is added to the body weight, and which body weight is used.
    @ViewBuilder
    private func bodyweightFooter(for exercise: StrengthExercise) -> some View {
        if let bodyweight = exercise.bodyweight ?? currentBodyweight {
            let formattedBodyweight = StrengthSetFormatter.string(forWeight: bodyweight, unit: weightUnit, locale: locale)
            Text("strength_bodyweight_footer_\(formattedBodyweight)")
        } else {
            Text("strength_bodyweight_footer_unknown")
        }
    }

    @ViewBuilder
    private func setRow(for set: Binding<StrengthSet>, number: Int, isBodyweight: Bool) -> some View {
        HStack(spacing: .small) {
            if isRecording {
                completionButton(for: set)
            }
            Text("strength_set_number_\(number)")
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            TextField("strength_set_repetitions_placeholder", value: repetitionsBinding(for: set), format: .number.precision(.fractionLength(0)))
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: 64)
            Text(verbatim: "×")
                .foregroundStyle(.secondary)
            if isBodyweight {
                // the weight of a bodyweight exercise is added to the body, e.g. with a dip belt
                Text("strength_set_bodyweight_plus")
                    .foregroundStyle(.secondary)
                    .fixedSize()
            }
            MeasurementTextField(
                isBodyweight ? "strength_set_added_weight_placeholder" : "strength_set_weight_placeholder",
                measurement: weightBinding(for: set),
                unit: weightUnit,
                fractionLength: 0...2
            )
            .multilineTextAlignment(.trailing)
            .frame(maxWidth: 120)
        }
    }

    /// Marks a set as done, which starts the rest timer, or undoes that. A set needs repetitions to be done.
    @ViewBuilder
    private func completionButton(for set: Binding<StrengthSet>) -> some View {
        let isDone = set.wrappedValue.completionDate != nil
        Button {
            set.wrappedValue.completionDate = isDone ? nil : .now
        } label: {
            Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                .font(.title2)
                .foregroundStyle(isDone ? AnyShapeStyle(Color.green) : AnyShapeStyle(.secondary))
                .contentTransition(.symbolEffect(.replace))
        }
        .buttonStyle(.borderless)
        .disabled(!isDone && set.wrappedValue.repetitions <= 0)
        .sensoryFeedback(.success, trigger: isDone) { _, newValue in newValue }
        .accessibilityLabel(Text(isDone ? "strength_set_mark_not_done" : "strength_set_mark_done"))
    }

    /// - parameter isRecording: Whether the workout is being recorded, so that each set can be marked as done when it is finished.
    init(
        exercises: Binding<[StrengthExercise]>,
        previousExercises: [StrengthExercise],
        currentBodyweight: Double?,
        isRecording: Bool = false
    ) {
        self._exercises = exercises
        self.previousExercises = previousExercises
        self.currentBodyweight = currentBodyweight
        self.isRecording = isRecording
    }

    private func repetitionsBinding(for set: Binding<StrengthSet>) -> Binding<Int?> {
        .init {
            set.wrappedValue.repetitions > 0 ? set.wrappedValue.repetitions : nil
        } set: { repetitions in
            set.wrappedValue.repetitions = max(repetitions ?? 0, 0)
        }
    }

    private func weightBinding(for set: Binding<StrengthSet>) -> Binding<Measurement<UnitMass>?> {
        .init {
            set.wrappedValue.weight.map { .init(value: $0, unit: .kilograms) }
        } set: { measurement in
            let kilograms = measurement?.converted(to: .kilograms).value
            set.wrappedValue.weight = kilograms.flatMap { $0 > 0 ? $0 : nil }
        }
    }

    /// Adds the exercise with the sets it was last done with, or a single empty set if it was not done before.
    private func addExercise(_ type: StrengthExerciseType) {
        let previousSets = previousExercises.first { $0.type == type }?.sets ?? []
        let sets = previousSets.isEmpty
            ? [StrengthSet(repetitions: 0, weight: nil)]
            : previousSets.map { StrengthSet(repetitions: $0.repetitions, weight: $0.weight) }
        exercises.append(StrengthExercise(type: type, sets: sets))
    }

    /// Adds a set like the last one, as sets of an exercise are often repeated with the same weight.
    private func addSet(to exercise: Binding<StrengthExercise>) {
        let lastSet = exercise.wrappedValue.sets.last
        exercise.wrappedValue.sets.append(StrengthSet(repetitions: lastSet?.repetitions ?? 0, weight: lastSet?.weight))
    }

    private func move(exerciseWith id: StrengthExercise.ID, by offset: Int) {
        guard let index = exercises.firstIndex(where: { $0.id == id }) else { return }
        let destination = index + offset
        guard exercises.indices.contains(destination) else { return }
        exercises.swapAt(index, destination)
    }
}
