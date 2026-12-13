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

/// An exercise of a strength training workout with the sets done of it, in the order they were done.
public struct StrengthExercise: Codable, Hashable, Identifiable, Sendable {

    public var id: UUID
    public var type: StrengthExerciseType
    public var sets: [StrengthSet]
    /// The body weight of the user in kilograms when the exercise was done, only kept for bodyweight exercises (see
    /// ``StrengthExerciseType/isBodyweight``), where the weight of a set is the weight added to the body. `nil` if it is not known.
    public var bodyweight: Double?

    /// The number of repetitions of all sets.
    public var repetitions: Int { sets.reduce(0) { $0 + $1.validRepetitions } }

    /// The volume load of all sets in kilograms, the sum of the repetitions times the load of each set, see ``load(of:)``.
    public var volume: Double {
        sets.reduce(0) { volume, set in
            guard let load = load(of: set) else { return volume }
            return volume + Double(set.validRepetitions) * load
        }
    }

    /// The highest one repetition maximum estimated from any of the sets, see ``StrengthSet/estimatedOneRepetitionMaximum``. For
    /// bodyweight exercises it includes the body weight, so it is `nil` if the body weight is not known.
    public var estimatedOneRepetitionMaximum: Double? {
        guard !type.isBodyweight || bodyweight != nil else { return nil }
        return sets.compactMap { set in
            load(of: set).flatMap { Calculation.estimateOneRepetitionMaximum(weight: $0, repetitions: set.repetitions) }
        }
        .max()
    }

    /// The weight that could be added to the body for a single repetition of a bodyweight exercise, the estimated one repetition
    /// maximum minus the body weight. `nil` for other exercises or if the body weight is not known.
    public var estimatedAddedOneRepetitionMaximum: Double? {
        guard type.isBodyweight, let bodyweight, let oneRepetitionMaximum = estimatedOneRepetitionMaximum else { return nil }
        return oneRepetitionMaximum - bodyweight
    }

    /// The weight moved in a set in kilograms: the weight of the set, plus the body weight for bodyweight exercises. `nil` if nothing
    /// is known to be moved, i.e. a set without weight of an exercise that is not a bodyweight exercise or whose body weight is unknown.
    public func load(of set: StrengthSet) -> Double? {
        let addedWeight = set.weight.flatMap { $0.isFinite && $0 > 0 ? $0 : nil }
        guard type.isBodyweight else { return addedWeight }
        guard let bodyweight, bodyweight.isFinite, bodyweight > 0 else { return addedWeight }
        return bodyweight + (addedWeight ?? 0)
    }

    public init(id: UUID = .init(), type: StrengthExerciseType, sets: [StrengthSet] = [], bodyweight: Double? = nil) {
        self.id = id
        self.type = type
        self.sets = sets
        self.bodyweight = bodyweight
    }
}

/// A set of a strength training exercise.
public struct StrengthSet: Codable, Hashable, Identifiable, Sendable {

    public var id: UUID
    public var repetitions: Int
    /// The weight lifted in kilograms, `nil` if no weight was used, e.g. for bodyweight exercises. For bodyweight exercises the weight is
    /// the weight added to the body, e.g. with a dip belt.
    public var weight: Double?
    /// When the set was marked as done while recording the workout, `nil` if it was not, e.g. for workouts entered afterwards.
    public var completionDate: Date?

    var validRepetitions: Int { max(repetitions, 0) }

    /// The volume load of the set in kilograms, the repetitions times the weight, without the body weight of bodyweight exercises.
    public var volume: Double {
        guard let weight, weight.isFinite, weight > 0 else { return 0 }
        return Double(validRepetitions) * weight
    }

    /// The weight that could be lifted once, estimated from the weight and repetitions of the set with the formula by Epley:
    /// `1RM = weight × (1 + repetitions / 30)`. `nil` if the set has no weight or repetitions, or too many repetitions for a meaningful
    /// estimate.
    public var estimatedOneRepetitionMaximum: Double? {
        weight.flatMap { Calculation.estimateOneRepetitionMaximum(weight: $0, repetitions: repetitions) }
    }

    public init(id: UUID = .init(), repetitions: Int, weight: Double?, completionDate: Date? = nil) {
        self.id = id
        self.repetitions = repetitions
        self.weight = weight
        self.completionDate = completionDate
    }
}

extension [StrengthExercise] {

    /// The exercises without sets that have no repetitions and without exercises that have no sets left, as they are to be saved.
    public var withoutEmptySets: [StrengthExercise] {
        compactMap { exercise in
            var exercise = exercise
            exercise.sets.removeAll { $0.repetitions <= 0 }
            return exercise.sets.isEmpty ? nil : exercise
        }
    }

    /// The exercises with the body weight kept for bodyweight exercises: the one stored with the exercise, or else the provided one.
    /// Other exercises have none.
    public func withBodyweight(_ currentBodyweight: Double?) -> [StrengthExercise] {
        map { exercise in
            var exercise = exercise
            exercise.bodyweight = exercise.type.isBodyweight ? exercise.bodyweight ?? currentBodyweight : nil
            return exercise
        }
    }

    /// The sets done in a recorded workout: if any set was marked as done, only the sets marked as done, as the others were planned,
    /// e.g. filled in from the last workout, but not done. Otherwise every set with repetitions, as the user did not mark the sets.
    public var withoutUnfinishedSets: [StrengthExercise] {
        guard lastCompletionDate != nil else { return withoutEmptySets }
        return compactMap { exercise in
            var exercise = exercise
            exercise.sets.removeAll { $0.completionDate == nil || $0.repetitions <= 0 }
            return exercise.sets.isEmpty ? nil : exercise
        }
    }

    /// When the last set was marked as done, `nil` if no set was.
    public var lastCompletionDate: Date? {
        flatMap(\.sets).compactMap(\.completionDate).max()
    }

    /// Where the next set to do is: the first set with repetitions that is not marked as done after the set marked as done last, or
    /// else the first such set at all. `nil` if every set with repetitions is done.
    public var nextSetIndices: (exercise: Int, set: Int)? {
        let positions = enumerated().flatMap { exerciseIndex, exercise in
            exercise.sets.indices.map { (exercise: exerciseIndex, set: $0) }
        }
        let isOpen = { (position: (exercise: Int, set: Int)) in
            let set = self[position.exercise].sets[position.set]
            return set.completionDate == nil && set.repetitions > 0
        }
        let lastDone = positions.lastIndex { position in
            let completionDate = self[position.exercise].sets[position.set].completionDate
            return completionDate != nil && completionDate == lastCompletionDate
        }
        if let lastDone, let next = positions[(lastDone + 1)...].first(where: isOpen) {
            return next
        }
        return positions.first(where: isOpen)
    }

    /// The exercises with the next set to do (see ``nextSetIndices``) marked as done at the provided date, `nil` if there is none.
    public func markingNextSetAsDone(at date: Date) -> [StrengthExercise]? {
        guard let next = nextSetIndices else { return nil }
        var exercises = self
        exercises[next.exercise].sets[next.set].completionDate = date
        return exercises
    }
}

/// The muscle group an exercise mainly trains, used to group the exercises.
public enum StrengthMuscleGroup: CaseIterable, Hashable, Identifiable, Sendable {

    case chest
    case back
    case shoulders
    case legs
    case arms

    public var id: Self { self }

    public var description: String {
        switch self {
        case .chest: .init(localized: "strength_muscle_group_chest", bundle: .module)
        case .back: .init(localized: "strength_muscle_group_back", bundle: .module)
        case .shoulders: .init(localized: "strength_muscle_group_shoulders", bundle: .module)
        case .legs: .init(localized: "strength_muscle_group_legs", bundle: .module)
        case .arms: .init(localized: "strength_muscle_group_arms", bundle: .module)
        }
    }

    /// The exercises of the catalogue that mainly train the muscle group.
    public var exercises: [StrengthExerciseType] {
        StrengthExerciseType.allCases.filter { $0.muscleGroup == self }
    }
}

/// The kind of a strength training exercise, either one of the common exercises or one named by the user.
public enum StrengthExerciseType: CaseIterable, Codable, CustomStringConvertible, Hashable, RawRepresentable, Sendable {

    // chest
    case benchPress
    case inclineBenchPress
    case dumbbellBenchPress
    case dumbbellFly
    case pushUp
    case dip
    // shoulders
    case overheadPress
    case dumbbellShoulderPress
    case lateralRaise
    case facePull
    // back
    case deadlift
    case pullUp
    case chinUp
    case latPulldown
    case barbellRow
    case dumbbellRow
    case seatedCableRow
    // legs
    case squat
    case frontSquat
    case bulgarianSplitSquat
    case lunge
    case legPress
    case romanianDeadlift
    case hipThrust
    case legExtension
    case legCurl
    case calfRaise
    // arms
    case barbellCurl
    case dumbbellCurl
    case hammerCurl
    case tricepsPushdown
    case skullCrusher
    /// An exercise not in the catalogue, with the name given by the user.
    case custom(name: String)

    private static let customPrefix = "custom:"

    public static var allCases: [StrengthExerciseType] {
        [
            .benchPress, .inclineBenchPress, .dumbbellBenchPress, .dumbbellFly, .pushUp, .dip,
            .overheadPress, .dumbbellShoulderPress, .lateralRaise, .facePull,
            .deadlift, .pullUp, .chinUp, .latPulldown, .barbellRow, .dumbbellRow, .seatedCableRow,
            .squat, .frontSquat, .bulgarianSplitSquat, .lunge, .legPress, .romanianDeadlift, .hipThrust, .legExtension, .legCurl,
            .calfRaise,
            .barbellCurl, .dumbbellCurl, .hammerCurl, .tricepsPushdown, .skullCrusher,
        ]
    }

    public init(rawValue: String) {
        if rawValue.hasPrefix(Self.customPrefix) {
            self = .custom(name: String(rawValue.dropFirst(Self.customPrefix.count)))
            return
        }
        self = Self.allCases.first { $0.rawValue == rawValue } ?? .custom(name: rawValue)
    }

    public var rawValue: String {
        switch self {
        case .benchPress: "bench_press"
        case .inclineBenchPress: "incline_bench_press"
        case .dumbbellBenchPress: "dumbbell_bench_press"
        case .dumbbellFly: "dumbbell_fly"
        case .pushUp: "push_up"
        case .dip: "dip"
        case .overheadPress: "overhead_press"
        case .dumbbellShoulderPress: "dumbbell_shoulder_press"
        case .lateralRaise: "lateral_raise"
        case .facePull: "face_pull"
        case .deadlift: "deadlift"
        case .pullUp: "pull_up"
        case .chinUp: "chin_up"
        case .latPulldown: "lat_pulldown"
        case .barbellRow: "barbell_row"
        case .dumbbellRow: "dumbbell_row"
        case .seatedCableRow: "seated_cable_row"
        case .squat: "squat"
        case .frontSquat: "front_squat"
        case .bulgarianSplitSquat: "bulgarian_split_squat"
        case .lunge: "lunge"
        case .legPress: "leg_press"
        case .romanianDeadlift: "romanian_deadlift"
        case .hipThrust: "hip_thrust"
        case .legExtension: "leg_extension"
        case .legCurl: "leg_curl"
        case .calfRaise: "calf_raise"
        case .barbellCurl: "barbell_curl"
        case .dumbbellCurl: "dumbbell_curl"
        case .hammerCurl: "hammer_curl"
        case .tricepsPushdown: "triceps_pushdown"
        case .skullCrusher: "skull_crusher"
        case .custom(let name): Self.customPrefix + name
        }
    }

    public var description: String {
        switch self {
        case .benchPress: .init(localized: "strength_exercise_bench_press", bundle: .module)
        case .inclineBenchPress: .init(localized: "strength_exercise_incline_bench_press", bundle: .module)
        case .dumbbellBenchPress: .init(localized: "strength_exercise_dumbbell_bench_press", bundle: .module)
        case .dumbbellFly: .init(localized: "strength_exercise_dumbbell_fly", bundle: .module)
        case .pushUp: .init(localized: "strength_exercise_push_up", bundle: .module)
        case .dip: .init(localized: "strength_exercise_dip", bundle: .module)
        case .overheadPress: .init(localized: "strength_exercise_overhead_press", bundle: .module)
        case .dumbbellShoulderPress: .init(localized: "strength_exercise_dumbbell_shoulder_press", bundle: .module)
        case .lateralRaise: .init(localized: "strength_exercise_lateral_raise", bundle: .module)
        case .facePull: .init(localized: "strength_exercise_face_pull", bundle: .module)
        case .deadlift: .init(localized: "strength_exercise_deadlift", bundle: .module)
        case .pullUp: .init(localized: "strength_exercise_pull_up", bundle: .module)
        case .chinUp: .init(localized: "strength_exercise_chin_up", bundle: .module)
        case .latPulldown: .init(localized: "strength_exercise_lat_pulldown", bundle: .module)
        case .barbellRow: .init(localized: "strength_exercise_barbell_row", bundle: .module)
        case .dumbbellRow: .init(localized: "strength_exercise_dumbbell_row", bundle: .module)
        case .seatedCableRow: .init(localized: "strength_exercise_seated_cable_row", bundle: .module)
        case .squat: .init(localized: "strength_exercise_squat", bundle: .module)
        case .frontSquat: .init(localized: "strength_exercise_front_squat", bundle: .module)
        case .bulgarianSplitSquat: .init(localized: "strength_exercise_bulgarian_split_squat", bundle: .module)
        case .lunge: .init(localized: "strength_exercise_lunge", bundle: .module)
        case .legPress: .init(localized: "strength_exercise_leg_press", bundle: .module)
        case .romanianDeadlift: .init(localized: "strength_exercise_romanian_deadlift", bundle: .module)
        case .hipThrust: .init(localized: "strength_exercise_hip_thrust", bundle: .module)
        case .legExtension: .init(localized: "strength_exercise_leg_extension", bundle: .module)
        case .legCurl: .init(localized: "strength_exercise_leg_curl", bundle: .module)
        case .calfRaise: .init(localized: "strength_exercise_calf_raise", bundle: .module)
        case .barbellCurl: .init(localized: "strength_exercise_barbell_curl", bundle: .module)
        case .dumbbellCurl: .init(localized: "strength_exercise_dumbbell_curl", bundle: .module)
        case .hammerCurl: .init(localized: "strength_exercise_hammer_curl", bundle: .module)
        case .tricepsPushdown: .init(localized: "strength_exercise_triceps_pushdown", bundle: .module)
        case .skullCrusher: .init(localized: "strength_exercise_skull_crusher", bundle: .module)
        case .custom(let name): name
        }
    }

    /// The muscle group the exercise mainly trains, `nil` for exercises named by the user.
    public var muscleGroup: StrengthMuscleGroup? {
        switch self {
        case .benchPress, .inclineBenchPress, .dumbbellBenchPress, .dumbbellFly, .pushUp, .dip: .chest
        case .overheadPress, .dumbbellShoulderPress, .lateralRaise, .facePull: .shoulders
        case .deadlift, .pullUp, .chinUp, .latPulldown, .barbellRow, .dumbbellRow, .seatedCableRow: .back
        case .squat, .frontSquat, .bulgarianSplitSquat, .lunge, .legPress, .romanianDeadlift, .hipThrust, .legExtension, .legCurl,
             .calfRaise: .legs
        case .barbellCurl, .dumbbellCurl, .hammerCurl, .tricepsPushdown, .skullCrusher: .arms
        case .custom: nil
        }
    }

    /// Indicates whether the body is lifted in the exercise, so that the weight of a set is the weight added to the body, if any.
    public var isBodyweight: Bool {
        switch self {
        case .pushUp, .dip, .pullUp, .chinUp: true
        default: false
        }
    }
}

extension Calculation {

    /// The metabolic equivalent of a strength training workout of which nothing but the duration is known, the value of the Compendium of
    /// Physical Activities for weight lifting at a moderate effort.
    public static let defaultStrengthTrainingMET: Double = 5.0
    /// The metabolic equivalent of light resistance training, e.g. a few sets with long rests, reached at ``lightStrengthTrainingSetsPerHour``.
    static let lightStrengthTrainingMET: Double = 3.5
    /// The metabolic equivalent of vigorous resistance training, e.g. power lifting or body building, reached at
    /// ``vigorousStrengthTrainingSetsPerHour``.
    static let vigorousStrengthTrainingMET: Double = 6.0
    static let lightStrengthTrainingSetsPerHour: Double = 10
    static let vigorousStrengthTrainingSetsPerHour: Double = 30

    /// Estimates of the one repetition maximum become unreliable with many repetitions.
    static let maximumRepetitionsForOneRepetitionMaximum = 15

    /// Estimates the weight that could be lifted once from a set with the formula by Epley: `1RM = weight × (1 + repetitions / 30)`.
    /// - returns: The estimate in the unit of the weight, `nil` without a weight or repetitions, or with too many repetitions for a
    ///   meaningful estimate.
    public static func estimateOneRepetitionMaximum(weight: Double, repetitions: Int) -> Double? {
        guard weight.isFinite, weight > 0, (1...maximumRepetitionsForOneRepetitionMaximum).contains(repetitions) else { return nil }
        return repetitions == 1 ? weight : weight * (1 + Double(repetitions) / 30)
    }

    /// The number of sets with at least one repetition.
    public static func calculateStrengthSets(of exercises: [StrengthExercise]) -> Int {
        exercises.reduce(0) { $0 + $1.sets.filter { $0.repetitions > 0 }.count }
    }

    /// The number of repetitions of all sets.
    public static func calculateStrengthRepetitions(of exercises: [StrengthExercise]) -> Int {
        exercises.reduce(0) { $0 + $1.repetitions }
    }

    /// The volume load of all sets in kilograms, see ``StrengthExercise/volume``.
    public static func calculateStrengthVolume(of exercises: [StrengthExercise]) -> Double {
        exercises.reduce(0) { $0 + $1.volume }
    }

    /// Estimates the metabolic equivalent (MET) of a strength training workout from the density of the training, the number of sets per
    /// active hour, as the rests between the sets make up most of a workout and determine its effort. Following the Compendium of Physical
    /// Activities, few sets with long rests count as light resistance training (3.5 MET) and many sets with short rests as vigorous
    /// weight lifting (6 MET), with a linear transition in between.
    /// - returns: The estimated MET or ``defaultStrengthTrainingMET`` if no sets were entered or the duration is unknown.
    public static func estimateStrengthTrainingMET(exercises: [StrengthExercise], activeDuration: TimeInterval?) -> Double {
        let sets = calculateStrengthSets(of: exercises)
        guard sets > 0, let activeDuration, activeDuration > 0 else { return defaultStrengthTrainingMET }
        let setsPerHour = Double(sets) / (activeDuration / 3600)
        let progress = (setsPerHour - lightStrengthTrainingSetsPerHour) / (vigorousStrengthTrainingSetsPerHour - lightStrengthTrainingSetsPerHour)
        return lightStrengthTrainingMET + (vigorousStrengthTrainingMET - lightStrengthTrainingMET) * min(max(progress, 0), 1)
    }

    /// Estimates the metabolic equivalent (MET) of a workout. For strength training it is estimated from the sets done within the active
    /// duration, see ``estimateStrengthTrainingMET(exercises:activeDuration:)``, for every other sport from the average speed, see
    /// ``WorkoutType/estimatedMET(averageSpeed:)``.
    public static func estimateMET(
        type: WorkoutType,
        averageSpeed: Double?,
        activeDuration: TimeInterval?,
        exercises: [StrengthExercise] = []
    ) -> Double {
        guard type == .strengthTraining else { return type.estimatedMET(averageSpeed: averageSpeed) }
        return estimateStrengthTrainingMET(exercises: exercises, activeDuration: activeDuration)
    }
}
