# Core: sync

Syncing workouts with other services such as Apple Health.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class DefaultSyncDelegate["DefaultSyncDelegate"] {
        <<class>>
        database: Database
        userDefaults: UserDefaults
    }
    class HealthSyncService["HealthSyncService"] {
        <<class>>
        identifier
        logger
        healthStore
        delegate: SyncDelegate?
        identifier: String
        authorizationStatus: PermissionStatus
        inwardSyncMode: SyncMode
        outwardSyncMode: SyncMode
        shouldSync: Bool
        userShouldBePromptedForAuth: Bool
        isAuthorizedToSyncOutward: Bool
        relevantAttributes: Set~any PartialKeyPath~Workout~ & Sendable~
        inwardSyncModePreferenceKey
        outwardSyncModePreferenceKey
        … 3 more
    }
    class HealthSyncService_SupportedHealthKitType["HealthSyncService.SupportedHealthKitType"] {
        <<enum>>
        sampleType: HKSampleType
        quanityType: HKQuantityType?
        quantityUnit: HKUnit?
        supportsCumulativeAggregation: Bool
        case workout
        case workoutRoute
        case sampleActiveEnergyBurned
        case sampleHeartRate
        case sampleDistanceWalkingRunning
        case sampleDistanceCycling
        case sampleDistanceSkatingSports
        case sampleDistanceDownhillSnowSports
        case sampleDistanceCrossCountrySkiing
        case sampleDistanceRowing
        … 3 more
    }
    class HealthSyncServiceError["HealthSyncServiceError"] {
        <<enum>>
        errorDescription: String?
        case objectNotFound
        case unsupportedActivityType
        case invalidHealthKitType
        case permissionPromptUnavailable
        case authorizationMissing
        case authorizationDenied
        case unknown
    }
    class SyncAction["SyncAction"] {
        <<enum>>
        description: String
        case none
        case upsert
        case delete
    }
    class SyncCounts["SyncCounts"] {
        <<struct>>
        upserted: Int
        deleted: Int
        hasChanges: Bool
    }
    class SyncDelegate["SyncDelegate"] {
        <<protocol>>
    }
    class SyncError["SyncError"] {
        <<enum>>
        errorDescription: String?
        case conflict
        case serviceUnavailable
        case authenticationRequired
        case networkError
        case unknown
        case alreadyUpToDate
        case workoutNotFinished
        case workoutNotSyncable
        case workoutNotFoundOnService
    }
    class SyncManager["SyncManager"] {
        <<class>>
        logger
        database: Database
        semaphore
        syncDelegate: any SyncDelegate
        syncServices: [any SyncService]
        cancellables: Set~AnyCancellable~
        recordingObservationTask: Task~Void, Never~?
        isStreamingChanges
        isRecording
    }
    class SyncMode["SyncMode"] {
        <<enum>>
        identifier: String
        date: Date?
        isEnabled: Bool
        syncStartDate: Date?
        case disabled
        case enabled
        case enabledFrom❨date: Date❩
    }
    class SyncService["SyncService"] {
        <<protocol>>
        identifier: String
        relevantAttributes: Set~PartialKeyPath~Workout~ & Sendable~
        outwardSyncMode: SyncMode
        isAuthorizedToSyncOutward: Bool
    }
    class WorkoutChangeSummary["WorkoutChangeSummary"] {
        <<struct>>
        wasInserted: Bool
        wasDeleted: Bool
        hadRelevantUpdate: Bool
        tombstoneId: UUID?
        tombstoneSource: String?
    }
    class WorkoutSyncOption["WorkoutSyncOption"] {
        <<struct>>
        serviceIdentifier: String
        action: Action
    }
    class WorkoutSyncOption_Action["WorkoutSyncOption.Action"] {
        <<enum>>
        case initialOutwardSync
        case outwardResync
        case inwardResync
    }
    class Database["Database"] {
        <<Core: database>>
    }
    class PermissionStatus["PermissionStatus"] {
        <<Core>>
    }
    class Workout["Workout"] {
        <<Core: model>>
    }
    DefaultSyncDelegate ..|> SyncDelegate
    DefaultSyncDelegate --> Database : database
    HealthSyncService ..|> SyncService
    HealthSyncService --> SyncDelegate : delegate
    HealthSyncService --> PermissionStatus : authorizationStatus
    HealthSyncService --> SyncMode : inwardSyncMode
    HealthSyncService --> Workout : relevantAttributes
    HealthSyncService *-- HealthSyncService_SupportedHealthKitType
    SyncManager --> Database : database
    SyncManager --> SyncDelegate : syncDelegate
    SyncManager --> SyncService : syncServices
    SyncService --> Workout : relevantAttributes
    SyncService --> SyncMode : outwardSyncMode
    WorkoutSyncOption --> WorkoutSyncOption_Action : action
    WorkoutSyncOption *-- WorkoutSyncOption_Action
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`DefaultSyncDelegate`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Sync/DefaultSyncDelegate.swift) | class | SyncDelegate | – |
| [`HealthSyncService`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Sync/Services/HealthSyncService.swift) | class | SyncService | – |
| [`HealthSyncService.SupportedHealthKitType`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Sync/Services/HealthSyncService.swift) | enum | CaseIterable | – |
| [`HealthSyncServiceError`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Sync/Services/HealthSyncServiceError.swift) | enum | LocalizedError | – |
| [`SyncAction`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Sync/SyncManager.swift) | enum | Hashable, CustomStringConvertible | – |
| [`SyncCounts`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Sync/SyncManager.swift) | struct | – | – |
| [`SyncDelegate`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Sync/SyncDelegate.swift) | protocol | AnyObject, Sendable | Protocol that exposes synchronization functionality from an external service to the core. |
| [`SyncError`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Sync/SyncError.swift) | enum | LocalizedError | – |
| [`SyncManager`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Sync/SyncManager.swift) | class | – | – |
| [`SyncMode`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Sync/SyncMode.swift) | enum | Codable, Hashable, Sendable | Enum whose cases indicate whether and if so since when changes should be synchronized. |
| [`SyncService`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Sync/SyncService.swift) | protocol | AnyObject, Sendable | Protocol that exposes synchronization functionality of an external service to receive data from the core. |
| [`WorkoutChangeSummary`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Sync/SyncManager.swift) | struct | – | Aggregated description of what happened to a single workout across all history events in a sync window. |
| [`WorkoutSyncOption`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Sync/WorkoutSyncOption.swift) | struct | Hashable, Sendable | A manual synchronisation that can be performed for a workout with a sync service. |
| [`WorkoutSyncOption.Action`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Sync/WorkoutSyncOption.swift) | enum | Hashable, Sendable | – |
