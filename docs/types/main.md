# Main screen

The tab view, the workouts tab and the recording bubble.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class MainRoutingScope["MainRoutingScope"] {
        <<struct>>
    }
    class MainScene["MainScene"] {
        <<struct>>
        core: JoesWorkoutAppCore
        scenePhase
    }
    class MainTab["MainTab"] {
        <<enum>>
        defaultPresentation: RoutePresentation
        titleKey: LocalizedStringKey
        systemImage: String
        case workouts
        case dashboard
    }
    class MainTabRoutingScope["MainTabRoutingScope"] {
        <<struct>>
        tab: MainTab
    }
    class RecordingBubble["RecordingBubble"] {
        <<struct>>
        reservedHeight: CGFloat
        size: CGFloat
        recorder: WorkoutRecorder
        duration: WorkoutMetric.ValueRepresentation
        accessibilityLabelKey: LocalizedStringKey
    }
    class WorkoutsTabScene["WorkoutsTabScene"] {
        <<struct>>
        core: JoesWorkoutAppCore
        router: Router
        finishedWorkouts: [Workout]
        largeTitleVisible: Bool?
        userName: String
        healthSyncService: HealthSyncService?
    }
    class JoesWorkoutAppCore["JoesWorkoutAppCore"] {
        <<Core>>
    }
    class WorkoutRecorder["WorkoutRecorder"] {
        <<Core: recording>>
    }
    class WorkoutMetric_ValueRepresentation["WorkoutMetric.ValueRepresentation"] {
        <<Core: statistics>>
    }
    class Workout["Workout"] {
        <<Core: model>>
    }
    class HealthSyncService["HealthSyncService"] {
        <<Core: sync>>
    }
    MainScene --> JoesWorkoutAppCore : core
    MainTabRoutingScope --> MainTab : tab
    RecordingBubble --> WorkoutRecorder : recorder
    RecordingBubble --> WorkoutMetric_ValueRepresentation : duration
    WorkoutsTabScene --> JoesWorkoutAppCore : core
    WorkoutsTabScene --> Workout : finishedWorkouts
    WorkoutsTabScene --> HealthSyncService : healthSyncService
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`MainRoutingScope`](../../App/Features/Main/MainRoutingScope.swift) | struct | RoutingScope | – |
| [`MainScene`](../../App/Features/Main/MainScene.swift) | struct | View | – |
| [`MainTab`](../../App/Features/Main/MainTab.swift) | enum | RouteProtocol, CaseIterable | The tabs of the main scene, each hosted in a branch of the root router node. |
| [`MainTabRoutingScope`](../../App/Features/Main/MainTab.swift) | struct | RoutingScope | Pushes the routes belonging to a tab onto its navigation stack and passes everything else on to MainRoutingScope, so routes shared by all tabs are presented the same way from each of them. |
| [`RecordingBubble`](../../App/Features/Main/RecordingBubble.swift) | struct | View | A button floating in the lower right corner of the main tabs, which opens the recording scene to start a workout or shows the duration of the workout in progress. |
| [`WorkoutsTabScene`](../../App/Features/Main/WorkoutsTabScene.swift) | struct | View | – |
