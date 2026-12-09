# Recording

Recording a workout.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class RecordingButtons["RecordingButtons"] {
        <<struct>>
        isRecording: Bool
        isPaused: Bool
        startAction: ❨❩ → Void
        endAction: ❨❩ → Void
        pauseAction: ❨❩ → Void
        resumeAction: ❨❩ → Void
        addManuallyAction: ❨❨❩ → Void❩?
        scanRowingMonitorAction: ❨❨❩ → Void❩?
        logStrengthTrainingAction: ❨❨❩ → Void❩?
    }
    class RecordingRoute["RecordingRoute"] {
        <<struct>>
    }
    class RecordingScene["RecordingScene"] {
        <<struct>>
        environment
        modelContext
        core: JoesWorkoutAppCore
        userPreferences: UserPreferences
        node: RouterNode
        error: Error?
        permissionNoticeIsPresented: Bool
        finishedWorkoutID: Workout.ID?
        showRowingScan
        scannedDraft: WorkoutDraft?
        reviewRequestWorkoutThreshold
        padding: Spacing
        errorIsPresented: Binding~Bool~
        duration: WorkoutMetric.ValueRepresentation
        … 2 more
    }
    class SavedWorkoutNotice["SavedWorkoutNotice"] {
        <<struct>>
        open: ❨❩ → Void
        delete: ❨❩ → Void
        dismiss: ❨❩ → Void
    }
    class JoesWorkoutAppCore["JoesWorkoutAppCore"] {
        <<Core>>
    }
    class UserPreferences["UserPreferences"] {
        <<Core: preferences>>
    }
    class RouteCluster_ID["RouteCluster.ID"] {
        <<Dashboard>>
    }
    class WorkoutDraft["WorkoutDraft"] {
        <<Workout editing>>
    }
    class Spacing["Spacing"] {
        <<Shared views>>
    }
    class WorkoutMetric_ValueRepresentation["WorkoutMetric.ValueRepresentation"] {
        <<Core: statistics>>
    }
    class WorkoutType["WorkoutType"] {
        <<Core: model>>
    }
    RecordingScene --> JoesWorkoutAppCore : core
    RecordingScene --> UserPreferences : userPreferences
    RecordingScene --> RouteCluster_ID : finishedWorkoutID
    RecordingScene --> WorkoutDraft : scannedDraft
    RecordingScene --> Spacing : padding
    RecordingScene --> WorkoutMetric_ValueRepresentation : duration
    RecordingScene --> WorkoutType : workoutTypeBinding
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`RecordingButtons`](../../App/Features/Recording/RecordingButtons.swift) | struct | View | – |
| [`RecordingRoute`](../../App/Features/Recording/RecordingRoute.swift) | struct | RouteProtocol | – |
| [`RecordingScene`](../../App/Features/Recording/RecordingScene.swift) | struct | View | – |
| [`SavedWorkoutNotice`](../../App/Features/Recording/SavedWorkoutNotice.swift) | struct | View | – |
