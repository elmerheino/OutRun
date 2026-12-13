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

import Foundation
@testable import JoesWorkoutAppCore
import Testing

@Suite("Sport Tests")
struct SportTests {
    
    private let start = Date(timeIntervalSinceReferenceDate: 0)
    
    private func date(_ offset: TimeInterval) -> Date {
        start.addingTimeInterval(offset)
    }
    
    private func workout(
        type: WorkoutType,
        distance: Double,
        duration: TimeInterval,
        repetitions: Int? = nil,
        heartRates: [RawWorkoutHeartRateDataSample] = []
    ) -> RawWorkout {
        RawWorkout(
            id: UUID(),
            type: type,
            distance: distance,
            startDate: start,
            endDate: date(duration),
            energy: nil,
            repetitions: repetitions,
            isRace: false,
            name: nil,
            comment: nil,
            creationDate: start,
            lastEditDate: start,
            source: .native,
            heartRates: heartRates
        )
    }
    
    // MARK: Workout Types
    
    @Test("Raw Values Round Trip")
    func rawValuesRoundTrip() {
        for type in WorkoutType.allCases {
            #expect(WorkoutType(rawValue: type.rawValue) == type)
        }
        #expect(WorkoutType(rawValue: "kayaking") == .unknown(rawValue: "kayaking"))
    }
    
    @Test("Indoor Workout Types")
    func indoorWorkoutTypes() {
        #expect(WorkoutType.allCases.filter(\.isIndoor) == [.indoorRowing, .poolSwimming, .strengthTraining])
    }
    
    @Test("HealthKit Types Round Trip")
    func healthKitTypesRoundTrip() {
        for type in WorkoutType.allCases {
            #expect(WorkoutType(hkType: type.healthKitType) == type)
        }
    }
    
    // MARK: Sport Metrics
    
    @Test("Rowing Power")
    func rowingPower() throws {
        // a split of 2:00 /500 m corresponds to roughly 203 W on rowing machines
        let speed = Measurement<UnitSpeed>(value: 500.0 / 120.0, unit: .metersPerSecond)
        let power = try #require(Calculation.calculateRowingPower(averageSpeed: speed))
        #expect(abs(power.converted(to: .watts).value - 202.5) < 1)
        #expect(Calculation.calculateRowingPower(averageSpeed: .init(value: 0, unit: .metersPerSecond)) == nil)
    }
    
    @Test("Stroke Metrics")
    func strokeMetrics() throws {
        let rowing = workout(type: .indoorRowing, distance: 6000, duration: 30 * 60, repetitions: 780)
        #expect(WorkoutMetric.strokeRate.value(for: rowing) == .ratePerMinute(26))
        #expect(WorkoutMetric.distancePerStroke.value(for: rowing) == .shortDistanceMeasurement(.init(value: 6000.0 / 780.0, unit: .meters)))
        #expect(WorkoutMetric.split.value(for: rowing) != nil)
        #expect(WorkoutMetric.averagePower.value(for: rowing) != nil)
        #expect(WorkoutMetric.repetitions.description(for: .indoorRowing) == WorkoutMetric.repetitions.description(for: .poolSwimming))
        let running = workout(type: .running, distance: 10_000, duration: 3600, repetitions: 9000)
        #expect(WorkoutMetric.strokeRate.value(for: running) == nil)
        #expect(WorkoutMetric.split.value(for: running) == nil)
        #expect(WorkoutMetric.averagePower.value(for: running) == nil)
    }
    
    @Test("Ski Runs")
    func skiRuns() {
        // two descents of 200 m with a lift ride in between and some noise on the way down
        let firstRun = stride(from: 1800, through: 1600, by: -2).enumerated().map { index, altitude in Float(altitude) + (index.isMultiple(of: 2) ? 1.5 : -1.5) }
        let liftRide = stride(from: 1600, through: 1800, by: 4).map { Float($0) }
        let secondRun = stride(from: 1800, through: 1600, by: -2).map { Float($0) }
        #expect(Calculation.calculateSkiRuns(from: firstRun + liftRide + secondRun) == 2)
        // small bumps do not count as runs
        let bumps = (0..<200).map { Float(1000 + 8 * sin(Double($0) / 10)) }
        #expect(Calculation.calculateSkiRuns(from: bumps) == 0)
        #expect(Calculation.calculateSkiRuns(from: [Float]()) == nil)
    }
    
    // MARK: Energy
    
    @Test("Duration Based Energy")
    func durationBasedEnergy() throws {
        // 30 minutes of rowing at a split of 2:30 /500 m (about 104 W, 7.2 MET) for 70 kg
        let energy = try #require(Calculation.calculateBurnedEnergy(weight: 70, distance: 6000, activeDuration: 30 * 60, workoutType: .indoorRowing))
        let kilocalories = Measurement(value: energy, unit: UnitEnergy.joules).converted(to: .kilocalories).value
        #expect((240...260).contains(kilocalories))
        // without a distance a default intensity is used
        #expect(Calculation.calculateBurnedEnergy(weight: 70, distance: 0, activeDuration: 30 * 60, workoutType: .poolSwimming) != nil)
        #expect(Calculation.calculateBurnedEnergy(weight: nil, distance: 0, activeDuration: 30 * 60, workoutType: .poolSwimming) == nil)
        // distance based workout types are unaffected by the duration
        #expect(
            Calculation.calculateBurnedEnergy(weight: 70, distance: 10_000, activeDuration: 3600, workoutType: .running)
                == Calculation.calculateBurnedEnergy(weight: 70, distance: 10_000, workoutType: .running)
        )
    }
    
    // MARK: Impact
    
    @Test("Estimated Impact")
    func estimatedImpact() throws {
        let walk = try #require(Calculation.calculateImpact(for: workout(type: .walking, distance: 5000, duration: 3600)))
        #expect(walk.method == .estimation)
        #expect(walk.intensity == .light)
        #expect(walk.jointImpact == .low)
        let run = try #require(Calculation.calculateImpact(for: workout(type: .running, distance: 12_000, duration: 3600)))
        #expect(run.load > walk.load)
        #expect(run.intensity > walk.intensity)
        #expect(run.jointImpact == .high)
        let swim = try #require(Calculation.calculateImpact(for: workout(type: .poolSwimming, distance: 2000, duration: 2400)))
        #expect(swim.jointImpact == .low)
    }
    
    @Test("Heart Rate Impact")
    func heartRateImpact() throws {
        // 30 minutes at 150 bpm with the default maximum heart rate of 190 and resting heart rate of 60
        let heartRates = stride(from: 0, through: 1800, by: 5).map { RawWorkoutHeartRateDataSample(heartRate: 150, timestamp: date(Double($0))) }
        let impact = try #require(Calculation.calculateImpact(for: workout(type: .cycling, distance: 15_000, duration: 1800, heartRates: heartRates)))
        #expect(impact.method == .heartRate)
        // TRIMP = 30 min * 0.692 * 0.64 * e^(1.92 * 0.692) ≈ 50
        #expect((45...55).contains(impact.load))
        #expect(impact.intensity == .moderate)
        // too few samples fall back to the estimation
        let sparse = Array(heartRates.prefix(10))
        let estimated = try #require(Calculation.calculateImpact(for: workout(type: .cycling, distance: 15_000, duration: 1800, heartRates: sparse)))
        #expect(estimated.method == .estimation)
    }
    
    @Test("Stress Score")
    func stressScore() throws {
        // an hour at the threshold of 11 MET, which running at 11 km/h is estimated at, scores 100
        let threshold = try #require(Calculation.calculateImpact(for: workout(type: .running, distance: 11_000, duration: 3600)))
        #expect(threshold.stressScore == 100)
        // half the time at the same intensity scores half
        let short = try #require(Calculation.calculateImpact(for: workout(type: .running, distance: 5500, duration: 1800)))
        #expect(short.stressScore == 50)
        // the intensity factor is squared: 3.5 MET for an hour is (3.5 / 11)² * 100 ≈ 10
        let walk = try #require(Calculation.calculateImpact(for: workout(type: .walking, distance: 5000, duration: 3600)))
        #expect(walk.stressScore == 10)
        #expect(Calculation.calculateStressScore(for: workout(type: .walking, distance: 5000, duration: 3600)).map { Int($0.rounded()) } == 10)
        #expect(Calculation.calculateStressScore(type: .running, averageSpeed: nil, activeDuration: 0) == 0)
    }
    
    // MARK: Training Load
    
    @Test("Training Load")
    func trainingLoad() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "UTC"))
        let day: TimeInterval = 24 * 3600
        // 100 every day for 42 days
        let scores = (0..<42).map { (date: date(Double($0) * day + 3600), stressScore: 100.0) }
        let days = Calculation.calculateTrainingLoad(stressScores: scores, through: date(41 * day), calendar: calendar)
        #expect(days.count == 42)
        let first = try #require(days.first)
        #expect(first.form == 0)
        // after one time constant the fitness reached 1 - 1/e of the daily stress
        let last = try #require(days.last)
        #expect(abs(last.fitness - 100 * (1 - exp(-1))) < 0.01)
        #expect(last.fatigue > last.fitness)
        #expect(last.form < 0)
        #expect(last.trend == .gaining)
        
        // resting for four weeks afterwards loses fitness and freshens up
        let rested = Calculation.calculateTrainingLoad(stressScores: scores, through: date(70 * day), calendar: calendar)
        #expect(rested.count == 71)
        let restedLast = try #require(rested.last)
        #expect(restedLast.stressScore == 0)
        #expect(restedLast.fitness < last.fitness)
        #expect(restedLast.trend == .losing)
        #expect(restedLast.form > 0)
        
        // workouts on the same day are added up, and none before the end date result in no days
        let sameDay = Calculation.calculateTrainingLoad(stressScores: [(date(0), 30), (date(3600), 20)], through: date(0), calendar: calendar)
        #expect(sameDay.map(\.stressScore) == [50])
        #expect(Calculation.calculateTrainingLoad(stressScores: [(date(2 * day), 30)], through: date(0), calendar: calendar).isEmpty)
    }
    
    @Test("Training Zones")
    func trainingZones() {
        #expect(TrainingTrend(rampRate: -5) == .losing)
        #expect(TrainingTrend(rampRate: -2) == .maintaining)
        #expect(TrainingTrend(rampRate: 0) == .maintaining)
        #expect(TrainingTrend(rampRate: 2) == .gaining)
        #expect(TrainingTrend(rampRate: 12) == .overreaching)
        #expect(TrainingFormZone(form: -40) == .highRisk)
        #expect(TrainingFormZone(form: -20) == .optimal)
        #expect(TrainingFormZone(form: 0) == .neutral)
        #expect(TrainingFormZone(form: 10) == .fresh)
        #expect(TrainingFormZone(form: 30) == .transition)
    }
    
    // MARK: Recording
    
    @Test("Indoor Workouts Without Distance Are Kept")
    func indoorWorkoutsWithoutDistanceAreKept() async throws {
        let database = try await Database(isStoredInMemoryOnly: true)
        let indoor = try await database.initializeWorkout(with: .indoorRowing, startDate: start)
        let finalizedIndoor = try await database.finalizeWorkout(with: indoor.id, endDate: date(20 * 60))
        #expect(finalizedIndoor != nil)
        let shortIndoor = try await database.initializeWorkout(with: .poolSwimming, startDate: date(3600))
        #expect(try await database.finalizeWorkout(with: shortIndoor.id, endDate: date(3600 + 30)) == nil)
        let outdoor = try await database.initializeWorkout(with: .running, startDate: date(7200))
        #expect(try await database.finalizeWorkout(with: outdoor.id, endDate: date(7200 + 20 * 60)) == nil)
    }
}
