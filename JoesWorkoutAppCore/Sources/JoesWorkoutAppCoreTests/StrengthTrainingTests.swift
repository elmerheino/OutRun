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
@testable import JoesWorkoutAppCore
import Testing

@Suite("Strength Training Tests")
struct StrengthTrainingTests {

    private let start = Date(timeIntervalSinceReferenceDate: 0)

    /// Exercises with the provided number of sets of 8 repetitions at 60 kg.
    private func exercises(sets: Int) -> [StrengthExercise] {
        [StrengthExercise(type: .benchPress, sets: (0..<sets).map { _ in StrengthSet(repetitions: 8, weight: 60) })]
    }

    private func workout(duration: TimeInterval, exercises: [StrengthExercise]) -> RawWorkout {
        RawWorkout(
            id: UUID(),
            type: .strengthTraining,
            distance: 0,
            startDate: start,
            endDate: start.addingTimeInterval(duration),
            energy: nil,
            repetitions: nil,
            isRace: false,
            name: nil,
            comment: nil,
            creationDate: start,
            lastEditDate: start,
            source: .manuallyEntered,
            exercises: exercises
        )
    }

    // MARK: Exercises

    @Test("Exercise Raw Values Round Trip")
    func exerciseRawValuesRoundTrip() {
        for type in StrengthExerciseType.allCases {
            #expect(StrengthExerciseType(rawValue: type.rawValue) == type)
            #expect(type.muscleGroup != nil)
        }
        let custom = StrengthExerciseType.custom(name: "Cable Crossover")
        #expect(StrengthExerciseType(rawValue: custom.rawValue) == custom)
        #expect(custom.description == "Cable Crossover")
        #expect(StrengthExerciseType(rawValue: "zercher_squat") == .custom(name: "zercher_squat"))
        #expect(Set(StrengthExerciseType.allCases.map(\.rawValue)).count == StrengthExerciseType.allCases.count)
    }

    @Test("Common Exercises Are Included")
    func commonExercisesAreIncluded() {
        let common: [StrengthExerciseType] = [.benchPress, .overheadPress, .dumbbellRow, .squat, .frontSquat, .bulgarianSplitSquat, .deadlift]
        for exercise in common {
            #expect(StrengthExerciseType.allCases.contains(exercise))
        }
    }

    @Test("Volume And One Repetition Maximum")
    func volumeAndOneRepetitionMaximum() throws {
        let squat = StrengthExercise(type: .squat, sets: [
            StrengthSet(repetitions: 5, weight: 100),
            StrengthSet(repetitions: 5, weight: 100),
            StrengthSet(repetitions: 3, weight: 110),
            StrengthSet(repetitions: 0, weight: 120),
        ])
        let pullUp = StrengthExercise(type: .pullUp, sets: [StrengthSet(repetitions: 10, weight: nil)])
        #expect(Calculation.calculateStrengthVolume(of: [squat, pullUp]) == 1330)
        #expect(Calculation.calculateStrengthRepetitions(of: [squat, pullUp]) == 23)
        #expect(Calculation.calculateStrengthSets(of: [squat, pullUp]) == 4)
        // Epley: 100 kg × (1 + 5 / 30) ≈ 116.7 kg, 110 kg × (1 + 3 / 30) = 121 kg
        let oneRepetitionMaximum = try #require(squat.estimatedOneRepetitionMaximum)
        #expect(abs(oneRepetitionMaximum - 121) < 0.01)
        #expect(StrengthSet(repetitions: 1, weight: 140).estimatedOneRepetitionMaximum == 140)
        #expect(StrengthSet(repetitions: 30, weight: 20).estimatedOneRepetitionMaximum == nil)
        #expect(pullUp.estimatedOneRepetitionMaximum == nil)
    }

    @Test("Bodyweight Exercises Add The Weight To The Body")
    func bodyweightExercises() throws {
        let sets = [StrengthSet(repetitions: 10, weight: nil), StrengthSet(repetitions: 5, weight: 20)]
        let chinUps = StrengthExercise(type: .chinUp, sets: sets, bodyweight: 80)
        #expect(chinUps.load(of: sets[0]) == 80)
        #expect(chinUps.load(of: sets[1]) == 100)
        // 10 × 80 kg + 5 × (80 + 20) kg
        #expect(chinUps.volume == 1300)
        // Epley: 100 kg × (1 + 5 / 30) ≈ 116.7 kg, of which 80 kg are the body
        let oneRepetitionMaximum = try #require(chinUps.estimatedOneRepetitionMaximum)
        #expect(abs(oneRepetitionMaximum - 116.667) < 0.01)
        let addedWeight = try #require(chinUps.estimatedAddedOneRepetitionMaximum)
        #expect(abs(addedWeight - 36.667) < 0.01)

        // without a known body weight only the added weight counts and no maximum can be estimated
        let unknownBodyweight = StrengthExercise(type: .chinUp, sets: sets)
        #expect(unknownBodyweight.volume == 100)
        #expect(unknownBodyweight.estimatedOneRepetitionMaximum == nil)
        #expect(unknownBodyweight.estimatedAddedOneRepetitionMaximum == nil)

        // the body weight is ignored for other exercises
        let bench = StrengthExercise(type: .benchPress, sets: [StrengthSet(repetitions: 5, weight: 60)], bodyweight: 80)
        #expect(bench.volume == 300)
        #expect(bench.estimatedAddedOneRepetitionMaximum == nil)
    }

    @Test("Exercises Without Body Weight Can Be Read")
    func exercisesWithoutBodyweightCanBeRead() throws {
        let json = #"{"id":"6F9619FF-8B86-D011-B42D-00C04FC964FF","type":"chin_up","sets":[{"id":"7F9619FF-8B86-D011-B42D-00C04FC964FF","repetitions":8}]}"#
        let exercise = try JSONDecoder().decode(StrengthExercise.self, from: Data(json.utf8))
        #expect(exercise.type == .chinUp)
        #expect(exercise.bodyweight == nil)
        #expect(exercise.sets.first?.weight == nil)
    }

    @Test("Strength Metrics")
    func strengthMetrics() {
        let training = workout(duration: 3600, exercises: exercises(sets: 3))
        #expect(WorkoutMetric.sets.value(for: training) == .integerValue(3))
        #expect(WorkoutMetric.exercises.value(for: training) == .integerValue(1))
        #expect(WorkoutMetric.volume.value(for: training) == .weightMeasurement(.init(value: 1440, unit: .kilograms)))
        let empty = workout(duration: 3600, exercises: [])
        #expect(WorkoutMetric.sets.value(for: empty) == nil)
        #expect(WorkoutMetric.volume.value(for: empty) == nil)
    }

    // MARK: Estimates

    @Test("MET From Training Density")
    func metFromTrainingDensity() {
        // 12 sets per hour are close to light resistance training
        #expect(abs(Calculation.estimateStrengthTrainingMET(exercises: exercises(sets: 12), activeDuration: 3600) - 3.75) < 0.001)
        // 24 sets per hour
        #expect(abs(Calculation.estimateStrengthTrainingMET(exercises: exercises(sets: 24), activeDuration: 3600) - 5.25) < 0.001)
        // 30 sets in 45 minutes are vigorous
        #expect(Calculation.estimateStrengthTrainingMET(exercises: exercises(sets: 30), activeDuration: 45 * 60) == 6)
        // a few sets with long rests do not go below light resistance training
        #expect(Calculation.estimateStrengthTrainingMET(exercises: exercises(sets: 2), activeDuration: 3600) == 3.5)
        // without sets the default is used
        #expect(Calculation.estimateStrengthTrainingMET(exercises: [], activeDuration: 3600) == Calculation.defaultStrengthTrainingMET)
        #expect(WorkoutType.strengthTraining.estimatedMET(averageSpeed: nil) == Calculation.defaultStrengthTrainingMET)
    }

    @Test("Energy From Sets")
    func energyFromSets() throws {
        // 24 sets in an hour (5.25 MET) for 80 kg: 5.25 × 80 × 1 h = 420 kcal
        let energy = try #require(Calculation.calculateBurnedEnergy(
            weight: 80,
            distance: 0,
            activeDuration: 3600,
            workoutType: .strengthTraining,
            exercises: exercises(sets: 24)
        ))
        let kilocalories = Measurement(value: energy, unit: UnitEnergy.joules).converted(to: .kilocalories).value
        #expect(abs(kilocalories - 420) < 0.5)
        let withoutSets = try #require(Calculation.calculateBurnedEnergy(weight: 80, distance: 0, activeDuration: 3600, workoutType: .strengthTraining))
        #expect(abs(Measurement(value: withoutSets, unit: UnitEnergy.joules).converted(to: .kilocalories).value - 400) < 0.5)
    }

    @Test("Impact And Stress Score")
    func impactAndStressScore() throws {
        let dense = try #require(Calculation.calculateImpact(for: workout(duration: 3600, exercises: exercises(sets: 24))))
        #expect(dense.method == .strengthEstimation)
        #expect(dense.jointImpact == .moderate)
        // TSS = 1 h × (5.25 / 11)² × 100 ≈ 23
        #expect(dense.stressScore == 23)
        let sparse = try #require(Calculation.calculateImpact(for: workout(duration: 3600, exercises: exercises(sets: 12))))
        #expect(sparse.load < dense.load)
        #expect(sparse.stressScore < dense.stressScore)
        let stressScore = try #require(Calculation.calculateStressScore(for: workout(duration: 3600, exercises: exercises(sets: 24))))
        #expect(Int(stressScore.rounded()) == dense.stressScore)
    }

    // MARK: Storage

    @Test("Backups Without Exercises Can Be Read")
    func backupsWithoutExercisesCanBeRead() throws {
        let running = RawWorkout(
            id: UUID(),
            type: .running,
            distance: 5000,
            startDate: start,
            endDate: start.addingTimeInterval(1800),
            energy: nil,
            repetitions: nil,
            isRace: false,
            name: nil,
            comment: nil,
            creationDate: start,
            lastEditDate: start,
            source: .native
        )
        let data = try JSONEncoder().encode(running)
        let json = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(json["exercises"] == nil)
        #expect(try JSONDecoder().decode(RawWorkout.self, from: data) == running)

        let training = workout(duration: 3600, exercises: exercises(sets: 3) + [StrengthExercise(type: .custom(name: "Sled Push"))])
        let decoded = try JSONDecoder().decode(RawWorkout.self, from: try JSONEncoder().encode(training))
        #expect(decoded == training)
    }

    @Test("Exercises Are Stored")
    func exercisesAreStored() async throws {
        let database = try await Database(isStoredInMemoryOnly: true)
        var training = workout(duration: 3600, exercises: exercises(sets: 4))
        try await database.insert(training)
        #expect(try await database.fetchWorkout(for: training.id).exercises == training.exercises)

        training.exercises = [StrengthExercise(type: .frontSquat, sets: [StrengthSet(repetitions: 5, weight: 80)])]
        training.lastEditDate = start.addingTimeInterval(60)
        try await database.upsert(training)
        #expect(try await database.fetchWorkout(for: training.id).exercises == training.exercises)
    }

    @Test("Only Sets Marked as Done Are Kept")
    func onlySetsMarkedAsDoneAreKept() {
        let done = start.addingTimeInterval(300)
        let planned = [
            StrengthExercise(type: .benchPress, sets: [
                StrengthSet(repetitions: 8, weight: 60, completionDate: start.addingTimeInterval(120)),
                StrengthSet(repetitions: 8, weight: 60, completionDate: done),
                StrengthSet(repetitions: 8, weight: 60)
            ]),
            StrengthExercise(type: .squat, sets: [StrengthSet(repetitions: 5, weight: 100)])
        ]
        #expect(planned.lastCompletionDate == done)
        let kept = planned.withoutUnfinishedSets
        #expect(kept.count == 1)
        #expect(kept.first?.sets.count == 2)

        // without any set marked as done every set with repetitions counts
        let unmarked = [StrengthExercise(type: .squat, sets: [StrengthSet(repetitions: 5, weight: 100), StrengthSet(repetitions: 0, weight: 100)])]
        #expect(unmarked.lastCompletionDate == nil)
        #expect(unmarked.withoutUnfinishedSets.first?.sets.count == 1)
    }

    @Test("Recorded Exercises Are Finalized")
    func recordedExercisesAreFinalized() async throws {
        let database = try await Database(isStoredInMemoryOnly: true)
        let identifier = try await database.initializeWorkout(with: .strengthTraining, startDate: start).id
        let recorded = [
            StrengthExercise(type: .benchPress, sets: [
                StrengthSet(repetitions: 8, weight: 60, completionDate: start.addingTimeInterval(120)),
                StrengthSet(repetitions: 6, weight: 60)
            ])
        ]
        try await database.updateExercises(recorded, ofWorkoutWith: identifier)
        #expect(try await database.fetchWorkout(for: identifier).exercises == recorded)

        let result = try #require(try await database.finalizeWorkout(with: identifier, endDate: start.addingTimeInterval(1800)))
        #expect(result.exercises.flatMap(\.sets).count == 1)
        #expect(result.repetitions == 8)
        #expect(result.energy != nil)
        await #expect(throws: (any Error).self) {
            try await database.updateExercises([], ofWorkoutWith: identifier)
        }
    }

    @Test("Next Set Follows the Set Done Last")
    func nextSetFollowsTheSetDoneLast() throws {
        let done = start.addingTimeInterval(60)
        var exercises = [
            StrengthExercise(type: .benchPress, sets: [
                StrengthSet(repetitions: 8, weight: 60),
                StrengthSet(repetitions: 8, weight: 60, completionDate: done),
                StrengthSet(repetitions: 0, weight: 60)
            ]),
            StrengthExercise(type: .squat, sets: [StrengthSet(repetitions: 5, weight: 100)])
        ]
        // the empty set is skipped and the skipped first set is only offered once nothing follows
        #expect(exercises.nextSetIndices?.exercise == 1)
        #expect(exercises.nextSetIndices?.set == 0)
        exercises = try #require(exercises.markingNextSetAsDone(at: done.addingTimeInterval(90)))
        #expect(exercises[1].sets[0].completionDate == done.addingTimeInterval(90))
        #expect(exercises.nextSetIndices?.exercise == 0)
        #expect(exercises.nextSetIndices?.set == 0)
        exercises = try #require(exercises.markingNextSetAsDone(at: done.addingTimeInterval(180)))
        #expect(exercises.nextSetIndices == nil)
        #expect(exercises.markingNextSetAsDone(at: .now) == nil)
    }
}
