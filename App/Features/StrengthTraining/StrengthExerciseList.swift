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
                HStack(alignment: .firstTextBaseline) {
                    Text(verbatim: exercise.type.description)
                        .font(.subheadline.weight(.semibold))
                    Spacer()
                    if exercise.type.isBodyweight, let bodyweight = exercise.bodyweight {
                        let formattedBodyweight = StrengthSetFormatter.string(forWeight: bodyweight, unit: weightUnit, locale: locale)
                        Text("strength_bodyweight_\(formattedBodyweight)")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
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
                        Text(verbatim: StrengthSetFormatter.string(
                            forOneRepetitionMaximum: oneRepetitionMaximum,
                            of: exercise,
                            unit: weightUnit,
                            locale: locale
                        ))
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

    /// Formats a set as its repetitions times its weight, e.g. "8 × 80 kg". The sets of bodyweight exercises are shown as the
    /// repetitions times the body weight plus the added weight, e.g. "8 × BW + 10 kg" or "8 × BW" without added weight.
    /// - parameter isBodyweight: Whether the weight of the set is added to the body.
    static func string(for set: StrengthSet, isBodyweight: Bool, unit: UnitMass, locale: Locale) -> String {
        let repetitions = set.repetitions.formatted(.number.locale(locale))
        let weight = set.weight.flatMap { $0 > 0 ? $0 : nil }
        if isBodyweight {
            guard let weight else {
                return String(localized: "strength_set_bodyweight_\(repetitions)", locale: locale)
            }
            let formattedWeight = string(forWeight: weight, unit: unit, locale: locale)
            return String(localized: "strength_set_bodyweight_\(repetitions)_plus_\(formattedWeight)", locale: locale)
        }
        guard let weight else {
            return String(localized: "strength_set_repetitions_only_\(set.repetitions)", locale: locale)
        }
        return "\(repetitions) × \(string(forWeight: weight, unit: unit, locale: locale))"
    }

    /// Formats the estimated one repetition maximum of an exercise. For bodyweight exercises it is shown as the body weight plus the
    /// weight that could be added, e.g. "BW + 25 kg", as the total load is less telling.
    static func string(forOneRepetitionMaximum oneRepetitionMaximum: Double, of exercise: StrengthExercise, unit: UnitMass, locale: Locale) -> String {
        guard let addedWeight = exercise.estimatedAddedOneRepetitionMaximum else {
            return string(forWeight: oneRepetitionMaximum, unit: unit, locale: locale)
        }
        let formattedWeight = string(forWeight: max(addedWeight, 0), unit: unit, locale: locale)
        return String(localized: "strength_bodyweight_plus_\(formattedWeight)", locale: locale)
    }
}
