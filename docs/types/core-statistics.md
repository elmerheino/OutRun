# Core: statistics

Metrics, impact estimation and grouping of workouts.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class DynamicTimeInterval["DynamicTimeInterval"] {
        <<enum>>
        case constant❨TimeInterval❩
        case increasing❨since: Date, offset: TimeInterval❩
    }
    class TrainingFormZone["TrainingFormZone"] {
        <<enum>>
        lowerBound: Double?
        upperBound: Double?
        case highRisk
        case optimal
        case neutral
        case fresh
        case transition
    }
    class TrainingLoadDay["TrainingLoadDay"] {
        <<struct>>
        date: Date
        stressScore: Double
        fitness: Double
        fatigue: Double
        form: Double
        rampRate: Double
        id: Date
        trend: TrainingTrend
        formZone: TrainingFormZone
    }
    class TrainingTrend["TrainingTrend"] {
        <<enum>>
        lowerBound: Double?
        upperBound: Double?
        case losing
        case maintaining
        case gaining
        case overreaching
    }
    class WorkoutImpact["WorkoutImpact"] {
        <<struct>>
        load: Int
        stressScore: Int
        intensity: Intensity
        jointImpact: WorkoutType.JointImpact
        method: Method
    }
    class WorkoutImpact_Intensity["WorkoutImpact.Intensity"] {
        <<enum>>
        description: String
        case recovery
        case light
        case moderate
        case hard
        case veryHard
    }
    class WorkoutImpact_Method["WorkoutImpact.Method"] {
        <<enum>>
        description: String
        case heartRate
        case estimation
        case strengthEstimation
    }
    class WorkoutMetric["WorkoutMetric"] {
        <<enum>>
        description: String
        case type
        case distance
        case ascent
        case descent
        case repetitions
        case date
        case activeDuration
        case pauseDuration
        case pace
        case startTime
        case endTime
        case averageHeartRate
        case maximumHeartRate
        … 12 more
    }
    class WorkoutMetric_ValueRepresentation["WorkoutMetric.ValueRepresentation"] {
        <<enum>>
        case type❨WorkoutType❩
        case longDistanceMeasurement❨Measurement~UnitLength~❩
        case shortDistanceMeasurement❨Measurement~UnitLength~❩
        case integerValue❨Int❩
        case day❨Date❩
        case timeOfDay❨Date❩
        case duration❨TimeInterval❩
        case increasingDuration❨_ since: Date, _ offset: TimeInterval❩
        case speedMeasurement❨Measurement~UnitSpeed~❩
        case paceMeasurement❨Measurement~UnitSpeed~❩
        case energyMeasurement❨Measurement~UnitEnergy~❩
        case heartRate❨UInt8❩
        case split❨Measurement~UnitSpeed~, distance: Measurement~UnitLength~❩
        case ratePerMinute❨Double❩
        … 2 more
    }
    class WorkoutType_JointImpact["WorkoutType.JointImpact"] {
        <<Core: model>>
    }
    TrainingLoadDay --> TrainingTrend : trend
    TrainingLoadDay --> TrainingFormZone : formZone
    WorkoutImpact --> WorkoutImpact_Intensity : intensity
    WorkoutImpact --> WorkoutType_JointImpact : jointImpact
    WorkoutImpact --> WorkoutImpact_Method : method
    WorkoutImpact *-- WorkoutImpact_Intensity
    WorkoutImpact *-- WorkoutImpact_Method
    WorkoutMetric *-- WorkoutMetric_ValueRepresentation
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`DynamicTimeInterval`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Statistics/DynamicTimeInterval.swift) | enum | Hashable, Sendable, Codable | – |
| [`TrainingFormZone`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Statistics/TrainingLoad.swift) | enum | Int, CaseIterable, Comparable, Sendable | How rested or fatigued the body is, judged by the form (TSB), with the zones commonly used with the performance management chart. |
| [`TrainingLoadDay`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Statistics/TrainingLoad.swift) | struct | Hashable, Identifiable, Sendable | The fitness, fatigue and form on one day, as in the performance management chart (PMC) by Coggan, which is based on Banister's impulse-response model. |
| [`TrainingTrend`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Statistics/TrainingLoad.swift) | enum | Int, CaseIterable, Comparable, Sendable | Whether fitness is gained, kept or lost, judged by the weekly ramp rate of the fitness (CTL). |
| [`WorkoutImpact`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Statistics/WorkoutImpact.swift) | struct | Hashable, Sendable | An estimation of how strenuous a workout was for the body. |
| [`WorkoutImpact.Intensity`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Statistics/WorkoutImpact.swift) | enum | Int, CaseIterable, Comparable, Sendable | – |
| [`WorkoutImpact.Method`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Statistics/WorkoutImpact.swift) | enum | Sendable | – |
| [`WorkoutMetric`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Statistics/WorkoutMetric.swift) | enum | CaseIterable, CustomStringConvertible, Sendable | – |
| [`WorkoutMetric.ValueRepresentation`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Statistics/WorkoutMetric.swift) | enum | Sendable, Hashable, Codable | – |
