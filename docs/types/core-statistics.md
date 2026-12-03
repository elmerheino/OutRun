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
    class WorkoutImpact["WorkoutImpact"] {
        <<struct>>
        load: Int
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
        … 9 more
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
        … 1 more
    }
    class WorkoutType_JointImpact["WorkoutType.JointImpact"] {
        <<Core: model>>
    }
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
| [`WorkoutImpact`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Statistics/WorkoutImpact.swift) | struct | Hashable, Sendable | An estimation of how strenuous a workout was for the body. |
| [`WorkoutImpact.Intensity`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Statistics/WorkoutImpact.swift) | enum | Int, CaseIterable, Comparable, Sendable | – |
| [`WorkoutImpact.Method`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Statistics/WorkoutImpact.swift) | enum | Sendable | – |
| [`WorkoutMetric`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Statistics/WorkoutMetric.swift) | enum | CaseIterable, CustomStringConvertible, Sendable | – |
| [`WorkoutMetric.ValueRepresentation`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Statistics/WorkoutMetric.swift) | enum | Sendable, Hashable, Codable | – |
