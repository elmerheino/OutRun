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

/// Lets the user choose an exercise from the common exercises grouped by muscle group, from the exercises they named before, or name a new
/// one by searching for it.
struct StrengthExercisePicker: View {

    @Environment(\.dismiss) private var dismiss
    @State private var searchText: String = ""

    /// The exercises named by the user in earlier workouts.
    private let customExercises: [StrengthExerciseType]
    private let onSelect: (StrengthExerciseType) -> Void

    private var trimmedSearchText: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// The name searched for, if no exercise is called exactly like it, so it can be added as an exercise of its own.
    private var newExerciseName: String? {
        let name = trimmedSearchText
        guard !name.isEmpty else { return nil }
        let allExercises = StrengthExerciseType.allCases + customExercises
        let exists = allExercises.contains { $0.description.compare(name, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame }
        return exists ? nil : name
    }

    var body: some View {
        NavigationStack {
            List {
                if let newExerciseName {
                    Section {
                        Button {
                            select(.custom(name: newExerciseName))
                        } label: {
                            Label("strength_exercise_add_custom_\(newExerciseName)", systemImage: "plus")
                        }
                    }
                }
                let matchingCustomExercises = customExercises.filter(matchesSearch)
                if !matchingCustomExercises.isEmpty {
                    Section("strength_exercise_picker_section_custom") {
                        exerciseButtons(for: matchingCustomExercises)
                    }
                }
                ForEach(StrengthMuscleGroup.allCases) { muscleGroup in
                    let exercises = muscleGroup.exercises.filter(matchesSearch)
                    if !exercises.isEmpty {
                        Section {
                            exerciseButtons(for: exercises)
                        } header: {
                            Text(verbatim: muscleGroup.description)
                        }
                    }
                }
            }
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: Text("strength_exercise_picker_search_prompt"))
            .navigationTitle("strength_exercise_picker_title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("cancel") { dismiss() }
                }
            }
        }
    }

    @ViewBuilder
    private func exerciseButtons(for exercises: [StrengthExerciseType]) -> some View {
        ForEach(exercises, id: \.self) { exercise in
            Button {
                select(exercise)
            } label: {
                Text(verbatim: exercise.description)
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(.rect)
            }
        }
    }

    init(customExercises: [StrengthExerciseType], onSelect: @escaping (StrengthExerciseType) -> Void) {
        self.customExercises = customExercises
        self.onSelect = onSelect
    }

    private func matchesSearch(_ exercise: StrengthExerciseType) -> Bool {
        let search = trimmedSearchText
        guard !search.isEmpty else { return true }
        return exercise.description.range(of: search, options: [.caseInsensitive, .diacriticInsensitive]) != nil
    }

    private func select(_ exercise: StrengthExerciseType) {
        onSelect(exercise)
        dismiss()
    }
}

#Preview {
    StrengthExercisePicker(customExercises: [.custom(name: "Cable Crossover")]) { _ in }
}
