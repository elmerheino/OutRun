# Workout editing

Editing a workout and adding one manually.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class QueriedWorkoutEditScene["QueriedWorkoutEditScene"] {
        <<struct>>
        id: Workout.ID
        addCloseButton: Bool
    }
    class WorkoutDraft["WorkoutDraft"] {
        <<struct>>
        type: WorkoutType
        startDate: Date
        endDate: Date
        distance: Double
        repetitions: Int?
        isReadFromPhoto: Bool
    }
    class WorkoutEditRoute["WorkoutEditRoute"] {
        <<struct>>
        id: Workout.ID?
        draft: WorkoutDraft?
    }
    class WorkoutEditScene["WorkoutEditScene"] {
        <<struct>>
        dismiss
        modelContext
        userPreferences: UserPreferences
        recentStrengthWorkouts: [Workout]
        selectedChartType: WorkoutChartMetric
        zoomLevel: ChartZoomLevel
        expandedPauseIds: Set~UUID~
        confirmRouteTruncation: Bool
        error: Error?
        sectionedRoute: CategorizedArray~Bool, any WorkoutRouteDataSampleProtocol~?
        sectionedHeartRates: CategorizedArray~Bool, any WorkoutHeartRateDataSampleProtocol~?
        name: String
        type: WorkoutType?
        isRace: Bool
        … 38 more
    }
    class WorkoutEditScene_EditablePause["WorkoutEditScene.EditablePause"] {
        <<struct>>
        id
        startDate: Date
        endDate: Date
        userInitiated: Bool
        duration: TimeInterval
    }
    class WorkoutEditScene_PoolLength["WorkoutEditScene.PoolLength"] {
        <<enum>>
        id: Double
        measurement: Measurement~UnitLength~
        case twentyFiveMetres
        case fiftyMetres
        case thirtyThreeMetres
        case twentyFiveYards
    }
    class RouteCluster_ID["RouteCluster.ID"] {
        <<Dashboard>>
    }
    class WorkoutType["WorkoutType"] {
        <<Core: model>>
    }
    class UserPreferences["UserPreferences"] {
        <<Core: preferences>>
    }
    class Workout["Workout"] {
        <<Core: model>>
    }
    class WorkoutChartMetric["WorkoutChartMetric"] {
        <<Shared views>>
    }
    class ChartZoomLevel["ChartZoomLevel"] {
        <<Shared views>>
    }
    class WorkoutRouteDataSampleProtocol["WorkoutRouteDataSampleProtocol"] {
        <<Core: model>>
    }
    class WorkoutHeartRateDataSampleProtocol["WorkoutHeartRateDataSampleProtocol"] {
        <<Core: model>>
    }
    class StrengthExercise["StrengthExercise"] {
        <<Core: model>>
    }
    class WorkoutProtocol["WorkoutProtocol"] {
        <<Core: model>>
    }
    class WorkoutPauseProtocol["WorkoutPauseProtocol"] {
        <<Core: model>>
    }
    QueriedWorkoutEditScene --> RouteCluster_ID : id
    WorkoutDraft --> WorkoutType : type
    WorkoutEditRoute --> RouteCluster_ID : id
    WorkoutEditRoute --> WorkoutDraft : draft
    WorkoutEditScene --> UserPreferences : userPreferences
    WorkoutEditScene --> Workout : recentStrengthWorkouts
    WorkoutEditScene --> WorkoutChartMetric : selectedChartType
    WorkoutEditScene --> ChartZoomLevel : zoomLevel
    WorkoutEditScene --> WorkoutRouteDataSampleProtocol : sectionedRoute
    WorkoutEditScene --> WorkoutHeartRateDataSampleProtocol : sectionedHeartRates
    WorkoutEditScene --> WorkoutType : type
    WorkoutEditScene --> WorkoutEditScene_PoolLength : poolLength
    WorkoutEditScene --> WorkoutEditScene_EditablePause : editablePauses
    WorkoutEditScene --> StrengthExercise : exercises
    WorkoutEditScene --> WorkoutProtocol : workout
    WorkoutEditScene --> WorkoutDraft : draft
    WorkoutEditScene_EditablePause ..|> WorkoutPauseProtocol
    WorkoutEditScene *-- WorkoutEditScene_EditablePause
    WorkoutEditScene *-- WorkoutEditScene_PoolLength
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`QueriedWorkoutEditScene`](../../App/Features/WorkoutEdit/QueriedWorkoutEditScene.swift) | struct | View | – |
| [`WorkoutDraft`](../../App/Features/WorkoutEdit/WorkoutDraft.swift) | struct | Hashable, Sendable | Values to fill in when creating a workout, for example read from a photo of a rowing machine's monitor. |
| [`WorkoutEditRoute`](../../App/Features/WorkoutEdit/WorkoutEditRoute.swift) | struct | RouteProtocol | – |
| [`WorkoutEditScene`](../../App/Features/WorkoutEdit/WorkoutEditScene.swift) | struct | View | – |
| [`WorkoutEditScene.EditablePause`](../../App/Features/WorkoutEdit/WorkoutEditScene.swift) | struct | Identifiable, WorkoutPauseProtocol | – |
| [`WorkoutEditScene.PoolLength`](../../App/Features/WorkoutEdit/WorkoutEditScene.swift) | enum | Double, CaseIterable, Identifiable | – |
