# Core

The core package's entry point, configuration and helpers.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class Calculation["Calculation"] {
        <<enum>>
    }
    class Calculation_PauseEvent["Calculation.PauseEvent"] {
        <<struct>>
        date: Date
        type: PauseEventType
    }
    class Calculation_PauseEventType["Calculation.PauseEventType"] {
        <<enum>>
        isPauseStart: Bool
        case pause
        case autoPause
        case resume
        case autoResume
    }
    class CoreMotionHelper["CoreMotionHelper"] {
        <<enum>>
    }
    class JoesWorkoutAppCore["JoesWorkoutAppCore"] {
        <<class>>
        moduleIdentifier
        logger
        database: Database?
        syncManager: SyncManager?
        config: JoesWorkoutAppCoreConfiguration
        syncServices: [any SyncService]
        userDefaults: UserDefaults
        modelContainer: ModelContainer
        recorder: WorkoutRecorder?
        userPreferences: UserPreferences?
        status: Status
        user: RawUser?
        orphanedWorkoutChildrenDeletedKey
    }
    class JoesWorkoutAppCoreConfiguration["JoesWorkoutAppCoreConfiguration"] {
        <<struct>>
        containerName: String?
        isStoredInMemoryOnly: Bool
        appGroupIdentifier: String?
        recordableDataTypes: RecordableDataTypes
    }
    class JoesWorkoutAppCoreError["JoesWorkoutAppCoreError"] {
        <<enum>>
        debugDescription: String
        errorDescription: String?
        case invalidNameProvided
        case notInitialized
        case setupNotRequired
        case newerWorkoutVersionExists
        case migrationRequired
    }
    class JoesWorkoutAppCoreScene["JoesWorkoutAppCoreScene"] {
        <<struct>>
        core: JoesWorkoutAppCore
        makeContent: ❨JoesWorkoutAppCoreStatus❩ → Content
    }
    class JoesWorkoutAppCoreStatus["JoesWorkoutAppCoreStatus"] {
        <<enum>>
        case initializing
        case needsSetup
        case initialized
        case failed❨Error❩
    }
    class PermissionStatus["PermissionStatus"] {
        <<enum>>
        isSufficient: Bool
        isRequestable: Bool
        requiresManualResolution: Bool
        permissiveness: Int
        debugDescription: String
        case undetermined
        case granted
        case limited
        case denied
        case unavailable
    }
    class PreviewConstants["PreviewConstants"] {
        <<enum>>
        coordinates: [CLLocationCoordinate2D]
        route: [RawWorkoutRouteDataSample]
        runningWorkout
        cyclingWorkout
    }
    class RecordableDataTypes["RecordableDataTypes"] {
        <<struct>>
        rawValue: Int
        location
        preciseAltitude
        steps
        all: RecordableDataTypes
    }
    class StaticWorkoutMapService["StaticWorkoutMapService"] {
        <<enum>>
        logger
        imageCache: Storage~String, UIImage~?
        cacheSize: Int
    }
    class StaticWorkoutMapService_StaticWorkoutMapServiceError["StaticWorkoutMapService.StaticWorkoutMapServiceError"] {
        <<enum>>
        debugDescription: String
        errorDescription: String?
        case noCoordinates
        case renderingFailed
    }
    class Database["Database"] {
        <<Core: database>>
    }
    class SyncManager["SyncManager"] {
        <<Core: sync>>
    }
    class SyncService["SyncService"] {
        <<Core: sync>>
    }
    class WorkoutRecorder["WorkoutRecorder"] {
        <<Core: recording>>
    }
    class UserPreferences["UserPreferences"] {
        <<Core: preferences>>
    }
    class LegacyMigrationProgressView_Status["LegacyMigrationProgressView.Status"] {
        <<Legacy migration>>
    }
    class RawUser["RawUser"] {
        <<Core: model>>
    }
    class RawWorkoutRouteDataSample["RawWorkoutRouteDataSample"] {
        <<Core: model>>
    }
    Calculation_PauseEvent --> Calculation_PauseEventType : type
    Calculation *-- Calculation_PauseEvent
    Calculation *-- Calculation_PauseEventType
    JoesWorkoutAppCore --> Database : database
    JoesWorkoutAppCore --> SyncManager : syncManager
    JoesWorkoutAppCore --> JoesWorkoutAppCoreConfiguration : config
    JoesWorkoutAppCore --> SyncService : syncServices
    JoesWorkoutAppCore --> WorkoutRecorder : recorder
    JoesWorkoutAppCore --> UserPreferences : userPreferences
    JoesWorkoutAppCore --> LegacyMigrationProgressView_Status : status
    JoesWorkoutAppCore --> RawUser : user
    JoesWorkoutAppCoreConfiguration --> RecordableDataTypes : recordableDataTypes
    JoesWorkoutAppCoreScene --> JoesWorkoutAppCore : core
    JoesWorkoutAppCoreScene --> JoesWorkoutAppCoreStatus : makeContent
    PreviewConstants --> RawWorkoutRouteDataSample : route
    StaticWorkoutMapService *-- StaticWorkoutMapService_StaticWorkoutMapServiceError
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`Calculation`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Calculation.swift) | enum | – | – |
| [`Calculation.PauseEvent`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Calculation.swift) | struct | – | – |
| [`Calculation.PauseEventType`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Calculation.swift) | enum | Int | – |
| [`CoreMotionHelper`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/CoreMotionHelper.swift) | enum | – | A helper containing static functions to assist with CoreMotion components. |
| [`JoesWorkoutAppCore`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/JoesWorkoutAppCore.swift) | class | – | – |
| [`JoesWorkoutAppCoreConfiguration`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/JoesWorkoutAppCoreConfiguration.swift) | struct | – | The configuration to set up functionality for JoesWorkoutAppCore. |
| [`JoesWorkoutAppCoreError`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/JoesWorkoutAppCoreError.swift) | enum | CustomDebugStringConvertible, LocalizedError | – |
| [`JoesWorkoutAppCoreScene`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/JoesWorkoutAppCoreScene.swift) | struct | Scene | – |
| [`JoesWorkoutAppCoreStatus`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/JoesWorkoutAppCoreStatus.swift) | enum | Equatable, Sendable | – |
| [`PermissionStatus`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/PermissionStatus.swift) | enum | Equatable, Sendable, CustomDebugStringConvertible | The authorization status of a system permission needed by the app. |
| [`PreviewConstants`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/PreviewConstants.swift) | enum | – | – |
| [`RecordableDataTypes`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/RecordableDataTypes.swift) | struct | OptionSet, Sendable, Hashable | An OptionSet of data that can be recorded during a workout. |
| [`StaticWorkoutMapService`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/StaticWorkoutMapService.swift) | enum | – | – |
| [`StaticWorkoutMapService.StaticWorkoutMapServiceError`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/StaticWorkoutMapService.swift) | enum | CustomDebugStringConvertible, Equatable, LocalizedError | Errors that can occur during map image creation |
