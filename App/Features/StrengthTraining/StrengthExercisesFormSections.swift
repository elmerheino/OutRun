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
            if exercises.isEmpty {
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
                setRow(for: $set, number: (exercise.wrappedValue.sets.firstIndex { $0.id == set.id } ?? 0) + 1)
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
        }
    }

    @ViewBuilder
    private func setRow(for set: Binding<StrengthSet>, number: Int) -> some View {
        HStack(spacing: .small) {
            Text("strength_set_number_\(number)")
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            TextField("strength_set_repetitions_placeholder", value: repetitionsBinding(for: set), format: .number.precision(.fractionLength(0)))
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: 64)
            Text(verbatim: "×")
                .foregroundStyle(.secondary)
            MeasurementTextField(
                "strength_set_weight_placeholder",
                measurement: weightBinding(for: set),
                unit: weightUnit,
                fractionLength: 0...2
            )
            .multilineTextAlignment(.trailing)
            .frame(maxWidth: 120)
        }
    }

    init(exercises: Binding<[StrengthExercise]>, previousExercises: [StrengthExercise]) {
        self._exercises = exercises
        self.previousExercises = previousExercises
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

extension [StrengthExercise] {

    /// The exercises without sets that have no repetitions and without exercises that have no sets left, as they are to be saved.
    var withoutEmptySets: [StrengthExercise] {
        compactMap { exercise in
            var exercise = exercise
            exercise.sets.removeAll { $0.repetitions <= 0 }
            return exercise.sets.isEmpty ? nil : exercise
        }
    }
}
