# Workout detail

The details of a workout.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class QueriedWorkoutDetailScene["QueriedWorkoutDetailScene"] {
        <<struct>>
        id: Workout.ID
        addCloseButton: Bool
    }
    class WorkoutDetailRoute["WorkoutDetailRoute"] {
        <<struct>>
        id: Workout.ID
    }
    class WorkoutDetailRoutingScope["WorkoutDetailRoutingScope"] {
        <<struct>>
    }
    class WorkoutDetailScene["WorkoutDetailScene"] {
        <<struct>>
        core: JoesWorkoutAppCore
        node: RouterNode
        openURL
        error: Error?
        confirmDelete: Bool
        sectionedRoute: CategorizedArray~Bool, any WorkoutRouteDataSampleProtocol~?
        sectionedHeartRates: CategorizedArray~Bool, any WorkoutHeartRateDataSampleProtocol~?
        sectionedAltitudes: Calculation.SectionedValues~Float~?
        sectionedSpeeds: Calculation.SectionedValues~Float~?
        sectionedPaces: Calculation.SectionedValues~Float~?
        impact: WorkoutImpact?
        routeCoordinates: [CLLocationCoordinate2D]
        metrics: SceneMetrics
        resolvedTintColor: CGColor?
        … 14 more
    }
    class WorkoutDetailScene_SceneMetrics["WorkoutDetailScene.SceneMetrics"] {
        <<struct>>
        size: CGSize
        topSafeAreaInset: CGFloat
    }
    class WorkoutImpactScale["WorkoutImpactScale"] {
        <<struct>>
        intensity: WorkoutImpact.Intensity
    }
    class WorkoutSyncButton["WorkoutSyncButton"] {
        <<struct>>
        core: JoesWorkoutAppCore
        didSucceed: Bool
        confirmReplacement: Bool
        error: Error?
        option: WorkoutSyncOption
        workoutIdentifier: UUID
        onCompletion: ❨❩ → Void
    }
    class RouteCluster_ID["RouteCluster.ID"] {
        <<Dashboard>>
    }
    class JoesWorkoutAppCore["JoesWorkoutAppCore"] {
        <<Core>>
    }
    class WorkoutRouteDataSampleProtocol["WorkoutRouteDataSampleProtocol"] {
        <<Core: model>>
    }
    class WorkoutHeartRateDataSampleProtocol["WorkoutHeartRateDataSampleProtocol"] {
        <<Core: model>>
    }
    class WorkoutImpact["WorkoutImpact"] {
        <<Core: statistics>>
    }
    class BackupType["BackupType"] {
        <<Settings>>
    }
    class BackupProcess["BackupProcess"] {
        <<Settings>>
    }
    class WorkoutSyncOption["WorkoutSyncOption"] {
        <<Core: sync>>
    }
    class WorkoutShareScene_Mode["WorkoutShareScene.Mode"] {
        <<Workout images>>
    }
    class WorkoutProtocol["WorkoutProtocol"] {
        <<Core: model>>
    }
    class WorkoutImpact_Intensity["WorkoutImpact.Intensity"] {
        <<Core: statistics>>
    }
    QueriedWorkoutDetailScene --> RouteCluster_ID : id
    WorkoutDetailRoute --> RouteCluster_ID : id
    WorkoutDetailScene --> JoesWorkoutAppCore : core
    WorkoutDetailScene --> WorkoutRouteDataSampleProtocol : sectionedRoute
    WorkoutDetailScene --> WorkoutHeartRateDataSampleProtocol : sectionedHeartRates
    WorkoutDetailScene --> WorkoutImpact : impact
    WorkoutDetailScene --> WorkoutDetailScene_SceneMetrics : metrics
    WorkoutDetailScene --> BackupType : backupTypeToShare
    WorkoutDetailScene --> BackupProcess : exportProcess
    WorkoutDetailScene --> WorkoutSyncOption : syncOptions
    WorkoutDetailScene --> WorkoutShareScene_Mode : shareImageMode
    WorkoutDetailScene --> WorkoutProtocol : workout
    WorkoutDetailScene *-- WorkoutDetailScene_SceneMetrics
    WorkoutImpactScale --> WorkoutImpact_Intensity : intensity
    WorkoutSyncButton --> JoesWorkoutAppCore : core
    WorkoutSyncButton --> WorkoutSyncOption : option
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`QueriedWorkoutDetailScene`](../../App/Features/WorkoutDetail/QueriedWorkoutDetailScene.swift) | struct | View | – |
| [`WorkoutDetailRoute`](../../App/Features/WorkoutDetail/WorkoutDetailRoute.swift) | struct | RouteProtocol | – |
| [`WorkoutDetailRoutingScope`](../../App/Features/WorkoutDetail/WorkoutDetailRoutingScope.swift) | struct | RoutingScope | – |
| [`WorkoutDetailScene`](../../App/Features/WorkoutDetail/WorkoutDetailScene.swift) | struct | View | – |
| [`WorkoutDetailScene.SceneMetrics`](../../App/Features/WorkoutDetail/WorkoutDetailScene.swift) | struct | Equatable, Sendable | The container geometry the layout depends on. |
| [`WorkoutImpactScale`](../../App/Features/WorkoutDetail/WorkoutImpactScale.swift) | struct | View | Shows the intensity of a workout on a scale from recovery to very hard. |
| [`WorkoutSyncButton`](../../App/Features/WorkoutDetail/WorkoutSyncButton.swift) | struct | View | – |
