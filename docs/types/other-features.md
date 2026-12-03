# Other features

Live Activities, log export and the donation prompt.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class DonationPromptCard["DonationPromptCard"] {
        <<struct>>
        action: ❨❩ → Void
        dismiss: ❨❩ → Void
    }
    class LogExporter["LogExporter"] {
        <<enum>>
        subsystems
        header
    }
    class LogExportModifier["LogExportModifier"] {
        <<struct>>
        isPresented: Bool
        isPreparing: Bool
        file: URL?
        isSharing: Bool
        error: Error?
        filename: String
    }
    class WorkoutLiveActivityService["WorkoutLiveActivityService"] {
        <<class>>
        minimumUpdateInterval: Duration
        logger
        core: JoesWorkoutAppCore
        activityID: Activity~WorkoutAttributes~.ID?
    }
    class JoesWorkoutAppCore["JoesWorkoutAppCore"] {
        <<Core>>
    }
    class WorkoutAttributes["WorkoutAttributes"] {
        <<Widgets>>
    }
    class RouteCluster_ID["RouteCluster.ID"] {
        <<Dashboard>>
    }
    WorkoutLiveActivityService --> JoesWorkoutAppCore : core
    WorkoutLiveActivityService --> WorkoutAttributes : activityID
    WorkoutLiveActivityService --> RouteCluster_ID : activityID
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`DonationPromptCard`](../../App/Features/DonationPrompt/DonationPromptCard.swift) | struct | View | – |
| [`LogExporter`](../../App/Features/LogExport/LogExporter.swift) | enum | – | Reads the log entries the app and JoesWorkoutAppCore wrote since the app was launched and formats them as CSV. |
| [`LogExportModifier`](../../App/Features/LogExport/LogExportModifier.swift) | struct | ViewModifier | – |
| [`WorkoutLiveActivityService`](../../App/Features/LiveActivity/WorkoutLiveActivityService.swift) | class | – | Keeps a live activity in sync with the workout recorded by the WorkoutRecorder of the core. |
