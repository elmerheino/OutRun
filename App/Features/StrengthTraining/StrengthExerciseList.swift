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

/// Lists the exercises of a strength training workout with their sets and the estimated one repetition maximum.
struct StrengthExerciseList: View {

    @Environment(\.locale) private var locale
    @Environment(UserPreferences.self) private var userPreferences

    private let exercises: [StrengthExercise]

    private var weightUnit: UnitMass { userPreferences.safeLiftingWeightUnit(for: locale) }

    var body: some View {
        ForEach(Array(exercises.enumerated()), id: \.element.id) { index, exercise in
            if index > 0 {
                Divider()
            }
            VStack(alignment: .leading, spacing: .small) {
                Text(verbatim: exercise.type.description)
                    .font(.subheadline.weight(.semibold))
                ForEach(Array(exercise.sets.enumerated()), id: \.element.id) { setIndex, set in
                    HStack {
                        Text("strength_set_number_\(setIndex + 1)")
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(verbatim: StrengthSetFormatter.string(for: set, isBodyweight: exercise.type.isBodyweight, unit: weightUnit, locale: locale))
                            .monospacedDigit()
                    }
                    .font(.subheadline)
                }
                if let oneRepetitionMaximum = exercise.estimatedOneRepetitionMaximum {
                    HStack {
                        Text("strength_estimated_one_repetition_maximum")
                        Spacer()
                        Text(verbatim: StrengthSetFormatter.string(forWeight: oneRepetitionMaximum, unit: weightUnit, locale: locale))
                            .monospacedDigit()
                    }
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    init(exercises: [StrengthExercise]) {
        self.exercises = exercises
    }
}

/// Formats the sets of strength training exercises, such as "8 × 80 kg".
enum StrengthSetFormatter {

    static func string(forWeight kilograms: Double, unit: UnitMass, locale: Locale) -> String {
        Measurement<UnitMass>.FormatStyle.measurement(
            width: .abbreviated,
            usage: .asProvided,
            numberFormatStyle: .number.precision(.fractionLength(0...1))
        )
        .locale(locale)
        .format(Measurement(value: kilograms, unit: UnitMass.kilograms).converted(to: unit))
    }

    /// - parameter isBodyweight: Whether the weight of the set is added to the body, so it is shown with a plus sign.
    static func string(for set: StrengthSet, isBodyweight: Bool, unit: UnitMass, locale: Locale) -> String {
        let repetitions = set.repetitions.formatted(.number.locale(locale))
        guard let weight = set.weight, weight > 0 else {
            return String(localized: "strength_set_repetitions_only_\(set.repetitions)", locale: locale)
        }
        let formattedWeight = (isBodyweight ? "+" : "") + string(forWeight: weight, unit: unit, locale: locale)
        return "\(repetitions) × \(formattedWeight)"
    }
}
