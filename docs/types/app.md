# App entry

The app's entry point and the parts of the app not in a feature folder.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class JoesWorkoutApp["JoesWorkoutApp"] {
        <<struct>>
        identifier
        logger
        core: JoesWorkoutAppCore
        backupService: BackupService
        liveActivityService: WorkoutLiveActivityService
        tipJarService: TipJarService
        mainRouter: Router
        showLegacyMigrationView: Bool
    }
    class JoesWorkoutAppCore["JoesWorkoutAppCore"] {
        <<Core>>
    }
    class BackupService["BackupService"] {
        <<Settings>>
    }
    class WorkoutLiveActivityService["WorkoutLiveActivityService"] {
        <<Other features>>
    }
    class TipJarService["TipJarService"] {
        <<Settings>>
    }
    JoesWorkoutApp --> JoesWorkoutAppCore : core
    JoesWorkoutApp --> BackupService : backupService
    JoesWorkoutApp --> WorkoutLiveActivityService : liveActivityService
    JoesWorkoutApp --> TipJarService : tipJarService
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`JoesWorkoutApp`](../../App/JoesWorkoutApp.swift) | struct | App | – |
