# Core: model

The SwiftData model, its schema versions and the raw (codable) forms of the data.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class Day["Day"] {
        <<struct>>
        dayIdentifier: String
        rawValue: String
        description: String
        debugDescription: String
        dayIdentifierFormat: String
    }
    class Day_ConversionError["Day.ConversionError"] {
        <<struct>>
        errorDescription: String?
    }
    class ModelMigrationPlan["ModelMigrationPlan"] {
        <<enum>>
        migratedValueKey
        schemas: [any VersionedSchema.Type]
        stages: [MigrationStage]
        migrateV2_0_0ToV2_0_1: MigrationStage
        migrateV2_0_1ToV2_0_2: MigrationStage
    }
    class ModelSchemaV2_0_0["ModelSchemaV2_0_0"] {
        <<enum>>
        versionIdentifier
        models: [any PersistentModel.Type]
    }
    class ModelSchemaV2_0_0_SyncServiceState["ModelSchemaV2_0_0.SyncServiceState"] {
        <<class>>
        id: String
        lastSyncDate: Date?
        lastSyncMode: SyncMode
        preferences: RawPreferences
    }
    class ModelSchemaV2_0_0_User["ModelSchemaV2_0_0.User"] {
        <<class>>
        id: UUID?
        name: String
        rawBirthday: String?
        weight: Double?
        sex: Sex?
        preferences: RawPreferences
        creationDate: Date
        lastEditDate: Date
    }
    class ModelSchemaV2_0_1["ModelSchemaV2_0_1"] {
        <<enum>>
        versionIdentifier
        models: [any PersistentModel.Type]
    }
    class ModelSchemaV2_0_1_SyncServiceMapping["ModelSchemaV2_0_1.SyncServiceMapping"] {
        <<class>>
        serviceIdentifier: String
        externalId: String?
        externalUrl: String?
        lastEditDateSynced: Date?
        rawSyncStatus: String
        workout: Workout?
    }
    class ModelSchemaV2_0_1_Workout["ModelSchemaV2_0_1.Workout"] {
        <<class>>
        id: UUID
        rawType: String
        distance: Double
        startDate: Date
        endDate: Date?
        energy: Double?
        repetitions: Int?
        isRace: Bool
        name: String?
        comment: String?
        creationDate: Date
        lastEditDate: Date
        rawSource: String
        route: [WorkoutRouteDataSample]
        … 4 more
    }
    class ModelSchemaV2_0_1_WorkoutEvent["ModelSchemaV2_0_1.WorkoutEvent"] {
        <<class>>
        rawType: Int
        timestamp: Date
        workout: Workout?
    }
    class ModelSchemaV2_0_1_WorkoutHeartRateDataSample["ModelSchemaV2_0_1.WorkoutHeartRateDataSample"] {
        <<class>>
        heartRate: UInt8
        timestamp: Date
        workout: Workout?
    }
    class ModelSchemaV2_0_1_WorkoutPause["ModelSchemaV2_0_1.WorkoutPause"] {
        <<class>>
        startDate: Date
        endDate: Date
        userInitiated: Bool
        workout: Workout?
    }
    class ModelSchemaV2_0_1_WorkoutRouteDataSample["ModelSchemaV2_0_1.WorkoutRouteDataSample"] {
        <<class>>
        timestamp: Date
        latitude: Double
        longitude: Double
        altitude: Float
        horizontalAccuracy: Float
        verticalAccuracy: Float
        speed: Float
        workout: Workout?
    }
    class ModelSchemaV2_0_2["ModelSchemaV2_0_2"] {
        <<enum>>
        versionIdentifier
        models: [any PersistentModel.Type]
    }
    class RawSyncServiceMapping["RawSyncServiceMapping"] {
        <<struct>>
        serviceIdentifier: String
        externalId: String?
        externalUrl: String?
        lastEditDateSynced: Date?
        syncStatus: WorkoutSyncStatus
    }
    class RawSyncServiceState["RawSyncServiceState"] {
        <<struct>>
        id: String
        lastSyncDate: Date?
        lastSyncMode: SyncMode
        preferences: RawPreferences
    }
    class RawUser["RawUser"] {
        <<struct>>
        id: UUID?
        name: String
        birthday: Day?
        weight: Double?
        sex: Sex?
        preferences: RawPreferences
        creationDate: Date
        lastEditDate: Date
    }
    class RawWorkout["RawWorkout"] {
        <<struct>>
        id: UUID
        type: WorkoutType
        distance: Double
        startDate: Date
        endDate: Date?
        energy: Double?
        repetitions: Int?
        isRace: Bool
        name: String?
        comment: String?
        creationDate: Date
        lastEditDate: Date
        source: WorkoutSource
        heartRates: [RawWorkoutHeartRateDataSample]
        … 5 more
    }
    class RawWorkout_CodingKeys["RawWorkout.CodingKeys"] {
        <<enum>>
        case id
        case type
        case distance
        case startDate
        case endDate
        case energy
        case repetitions
        case isRace
        case name
        case comment
        case creationDate
        case lastEditDate
        case source
        case heartRates
        … 5 more
    }
    class RawWorkoutEvent["RawWorkoutEvent"] {
        <<struct>>
        type: WorkoutEventType
        timestamp: Date
    }
    class RawWorkoutHeartRateDataSample["RawWorkoutHeartRateDataSample"] {
        <<struct>>
        heartRate: UInt8
        timestamp: Date
    }
    class RawWorkoutPause["RawWorkoutPause"] {
        <<struct>>
        startDate: Date
        endDate: Date
        userInitiated: Bool
    }
    class RawWorkoutRouteDataSample["RawWorkoutRouteDataSample"] {
        <<struct>>
        timestamp: Date
        latitude: Double
        longitude: Double
        altitude: Float
        horizontalAccuracy: Float
        verticalAccuracy: Float
        speed: Float
    }
    class Sex["Sex"] {
        <<enum>>
        description: String
        debugDescription: String
        case male
        case female
    }
    class StrengthExercise["StrengthExercise"] {
        <<struct>>
        id: UUID
        type: StrengthExerciseType
        sets: [StrengthSet]
        bodyweight: Double?
        repetitions: Int
        volume: Double
        estimatedOneRepetitionMaximum: Double?
        estimatedAddedOneRepetitionMaximum: Double?
    }
    class StrengthExerciseType["StrengthExerciseType"] {
        <<enum>>
        customPrefix
        allCases: [StrengthExerciseType]
        rawValue: String
        description: String
        muscleGroup: StrengthMuscleGroup?
        isBodyweight: Bool
        case benchPress
        case inclineBenchPress
        case dumbbellBenchPress
        case dumbbellFly
        case pushUp
        case dip
        case overheadPress
        case dumbbellShoulderPress
        … 25 more
    }
    class StrengthMuscleGroup["StrengthMuscleGroup"] {
        <<enum>>
        id: Self
        description: String
        exercises: [StrengthExerciseType]
        case chest
        case back
        case shoulders
        case legs
        case arms
    }
    class StrengthSet["StrengthSet"] {
        <<struct>>
        id: UUID
        repetitions: Int
        weight: Double?
        completionDate: Date?
        validRepetitions: Int
        volume: Double
        estimatedOneRepetitionMaximum: Double?
    }
    class SyncServiceMapping["SyncServiceMapping"] {
        <<class>>
        serviceIdentifier: String
        externalId: String?
        externalUrl: String?
        lastEditDateSynced: Date?
        rawSyncStatus: WorkoutSyncStatus.RawValue
        workout: Workout?
        syncStatus: WorkoutSyncStatus
    }
    class SyncServiceMappingProtocol["SyncServiceMappingProtocol"] {
        <<protocol>>
        serviceIdentifier: String
        externalId: String?
        externalUrl: String?
        lastEditDateSynced: Date?
        syncStatus: WorkoutSyncStatus
    }
    class SyncServiceState["SyncServiceState"] {
        <<class>>
        id: String
        lastSyncDate: Date?
        rawLastSyncMode: String?
        rawLastSyncModeDate: Date?
        preferences: RawPreferences
        lastSyncMode: SyncMode
    }
    class User["User"] {
        <<class>>
        id: UUID?
        name: String
        rawBirthday: String?
        weight: Double?
        rawSex: Sex.RawValue?
        preferences: RawPreferences
        creationDate: Date
        lastEditDate: Date
        sex: Sex?
        birthday: Day?
    }
    class UserProtocol["UserProtocol"] {
        <<protocol>>
        id: UUID?
        name: String
        birthday: Day?
        weight: Double?
        sex: Sex?
        preferences: RawPreferences
        creationDate: Date
        lastEditDate: Date
    }
    class Workout["Workout"] {
        <<class>>
        id: UUID
        rawType: WorkoutType.RawValue
        distance: Double
        startDate: Date
        endDate: Date?
        energy: Double?
        repetitions: Int?
        isRace: Bool
        name: String?
        comment: String?
        creationDate: Date
        lastEditDate: Date
        rawSource: WorkoutSource.RawValue
        rawExercises: Data?
        … 8 more
    }
    class WorkoutEvent["WorkoutEvent"] {
        <<class>>
        rawType: WorkoutEventType.RawValue
        timestamp: Date
        workout: Workout?
        type: WorkoutEventType
    }
    class WorkoutEventProtocol["WorkoutEventProtocol"] {
        <<protocol>>
        type: WorkoutEventType
        timestamp: Date
    }
    class WorkoutEventType["WorkoutEventType"] {
        <<enum>>
        rawValue: Int
        debugDescription: String
        healthKitType: HKWorkoutEventType?
        case lap
        case marker
        case segment
        case unknown❨rawValue: Int❩
    }
    class WorkoutHeartRateDataSample["WorkoutHeartRateDataSample"] {
        <<class>>
        heartRate: UInt8
        timestamp: Date
        workout: Workout?
    }
    class WorkoutHeartRateDataSampleProtocol["WorkoutHeartRateDataSampleProtocol"] {
        <<protocol>>
        heartRate: UInt8
        timestamp: Date
    }
    class WorkoutPause["WorkoutPause"] {
        <<class>>
        startDate: Date
        endDate: Date
        userInitiated: Bool
        workout: Workout?
    }
    class WorkoutPauseProtocol["WorkoutPauseProtocol"] {
        <<protocol>>
        startDate: Date
        endDate: Date
        userInitiated: Bool
        duration: TimeInterval
    }
    class WorkoutProtocol["WorkoutProtocol"] {
        <<protocol>>
        id: UUID
        type: WorkoutType
        distance: Double
        startDate: Date
        endDate: Date?
        energy: Double?
        repetitions: Int?
        isRace: Bool
        name: String?
        comment: String?
        creationDate: Date
        lastEditDate: Date
        source: WorkoutSource
        heartRates: [WorkoutHeartRateDataSampleType]
        … 5 more
    }
    class WorkoutRouteDataSample["WorkoutRouteDataSample"] {
        <<class>>
        timestamp: Date
        latitude: Double
        longitude: Double
        altitude: Float
        horizontalAccuracy: Float
        verticalAccuracy: Float
        speed: Float
        workout: Workout?
    }
    class WorkoutRouteDataSampleProtocol["WorkoutRouteDataSampleProtocol"] {
        <<protocol>>
        timestamp: Date
        latitude: Double
        longitude: Double
        altitude: Float
        horizontalAccuracy: Float
        verticalAccuracy: Float
        speed: Float
    }
    class WorkoutSource["WorkoutSource"] {
        <<enum>>
        shouldSyncOutward: Bool
        rawValue: String
        description: String
        case native
        case imported
        case manuallyEntered
        case syncService❨identifier: String❩
        case unknown❨rawValue: String❩
    }
    class WorkoutSyncStatus["WorkoutSyncStatus"] {
        <<enum>>
        casesWhereSyncShouldBeAttempted: [Self]
        rawValue: String
        case pending
        case synced
        case failed
        case conflict
        case unknown❨rawValue: String❩
    }
    class WorkoutType["WorkoutType"] {
        <<enum>>
        allCases: [WorkoutType]
        rawValue: String
        description: String
        debugDescription: String
        METSpeedMultiplier: Double
        healthKitType: HKWorkoutActivityType
        healthKitDistanceType: HealthSyncService.SupportedHealthKitType?
        healthKitRepetitionsType: HealthSyncService.SupportedHealthKitType?
        supportsAutomaticPause: Bool
        automaticPauseThresholds: ❨pauseThreshold: Double, resumeThreshold: Double❩?
        isIndoor: Bool
        countsSteps: Bool
        repetitionKind: RepetitionKind
        prefersSpeed: Bool
        … 15 more
    }
    class WorkoutType_JointImpact["WorkoutType.JointImpact"] {
        <<enum>>
        description: String
        case low
        case moderate
        case high
    }
    class WorkoutType_RepetitionKind["WorkoutType.RepetitionKind"] {
        <<enum>>
        case steps
        case cycleStrokes
        case strokes
        case lifts
    }
    class SyncMode["SyncMode"] {
        <<Core: sync>>
    }
    class HealthSyncService_SupportedHealthKitType["HealthSyncService.SupportedHealthKitType"] {
        <<Core: sync>>
    }
    Day *-- Day_ConversionError
    ModelSchemaV2_0_0_SyncServiceState --> SyncMode : lastSyncMode
    ModelSchemaV2_0_0 *-- ModelSchemaV2_0_0_SyncServiceState
    ModelSchemaV2_0_0_User --> Sex : sex
    ModelSchemaV2_0_0 *-- ModelSchemaV2_0_0_User
    ModelSchemaV2_0_1_SyncServiceMapping --> Workout : workout
    ModelSchemaV2_0_1 *-- ModelSchemaV2_0_1_SyncServiceMapping
    ModelSchemaV2_0_1_Workout --> WorkoutRouteDataSample : route
    ModelSchemaV2_0_1_Workout --> WorkoutHeartRateDataSample : heartRates
    ModelSchemaV2_0_1_Workout --> WorkoutPause : pauses
    ModelSchemaV2_0_1_Workout --> WorkoutEvent : events
    ModelSchemaV2_0_1_Workout --> SyncServiceMapping : serviceMappings
    ModelSchemaV2_0_1 *-- ModelSchemaV2_0_1_Workout
    ModelSchemaV2_0_1_WorkoutEvent --> Workout : workout
    ModelSchemaV2_0_1 *-- ModelSchemaV2_0_1_WorkoutEvent
    ModelSchemaV2_0_1_WorkoutHeartRateDataSample --> Workout : workout
    ModelSchemaV2_0_1 *-- ModelSchemaV2_0_1_WorkoutHeartRateDataSample
    ModelSchemaV2_0_1_WorkoutPause --> Workout : workout
    ModelSchemaV2_0_1 *-- ModelSchemaV2_0_1_WorkoutPause
    ModelSchemaV2_0_1_WorkoutRouteDataSample --> Workout : workout
    ModelSchemaV2_0_1 *-- ModelSchemaV2_0_1_WorkoutRouteDataSample
    RawSyncServiceMapping ..|> SyncServiceMappingProtocol
    RawSyncServiceMapping --> WorkoutSyncStatus : syncStatus
    RawSyncServiceState --> SyncMode : lastSyncMode
    RawUser ..|> UserProtocol
    RawUser --> Day : birthday
    RawUser --> Sex : sex
    RawWorkout ..|> WorkoutProtocol
    RawWorkout --> WorkoutType : type
    RawWorkout --> WorkoutSource : source
    RawWorkout --> RawWorkoutHeartRateDataSample : heartRates
    RawWorkout --> RawWorkoutRouteDataSample : route
    RawWorkout --> RawWorkoutPause : pauses
    RawWorkout --> RawWorkoutEvent : events
    RawWorkout --> RawSyncServiceMapping : serviceMappings
    RawWorkout --> StrengthExercise : exercises
    RawWorkout *-- RawWorkout_CodingKeys
    RawWorkoutEvent ..|> WorkoutEventProtocol
    RawWorkoutEvent --> WorkoutEventType : type
    RawWorkoutHeartRateDataSample ..|> WorkoutHeartRateDataSampleProtocol
    RawWorkoutPause ..|> WorkoutPauseProtocol
    RawWorkoutRouteDataSample ..|> WorkoutRouteDataSampleProtocol
    StrengthExercise --> StrengthExerciseType : type
    StrengthExercise --> StrengthSet : sets
    StrengthExerciseType --> StrengthMuscleGroup : muscleGroup
    StrengthMuscleGroup --> StrengthExerciseType : exercises
    SyncServiceMapping ..|> SyncServiceMappingProtocol
    SyncServiceMapping --> Workout : workout
    SyncServiceMapping --> WorkoutSyncStatus : syncStatus
    SyncServiceMappingProtocol --> WorkoutSyncStatus : syncStatus
    SyncServiceState --> SyncMode : lastSyncMode
    User ..|> UserProtocol
    User --> Sex : sex
    User --> Day : birthday
    UserProtocol --> Day : birthday
    UserProtocol --> Sex : sex
    Workout ..|> WorkoutProtocol
    Workout --> WorkoutRouteDataSample : route
    Workout --> WorkoutHeartRateDataSample : heartRates
    Workout --> WorkoutPause : pauses
    Workout --> WorkoutEvent : events
    Workout --> SyncServiceMapping : serviceMappings
    Workout --> WorkoutType : type
    Workout --> WorkoutSource : source
    Workout --> StrengthExercise : exercises
    WorkoutEvent ..|> WorkoutEventProtocol
    WorkoutEvent --> Workout : workout
    WorkoutEvent --> WorkoutEventType : type
    WorkoutEventProtocol --> WorkoutEventType : type
    WorkoutHeartRateDataSample ..|> WorkoutHeartRateDataSampleProtocol
    WorkoutHeartRateDataSample --> Workout : workout
    WorkoutPause ..|> WorkoutPauseProtocol
    WorkoutPause --> Workout : workout
    WorkoutProtocol --> WorkoutType : type
    WorkoutProtocol --> WorkoutSource : source
    WorkoutProtocol --> WorkoutEventType : events
    WorkoutProtocol --> StrengthExercise : exercises
    WorkoutRouteDataSample ..|> WorkoutRouteDataSampleProtocol
    WorkoutRouteDataSample --> Workout : workout
    WorkoutType --> HealthSyncService_SupportedHealthKitType : healthKitDistanceType
    WorkoutType --> WorkoutType_RepetitionKind : repetitionKind
    WorkoutType --> WorkoutType_JointImpact : jointImpact
    WorkoutType *-- WorkoutType_JointImpact
    WorkoutType *-- WorkoutType_RepetitionKind
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`Day`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Helper/Day.swift) | struct | RawRepresentable, Codable, CustomDebugStringConvertible, CustomStringConvertible, Hashable, Sendable | – |
| [`Day.ConversionError`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Helper/Day.swift) | struct | LocalizedError | – |
| [`ModelMigrationPlan`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/ModelMigrationPlan.swift) | enum | SchemaMigrationPlan | – |
| [`ModelSchemaV2_0_0`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Schema/ModelSchemaV2_0_0.swift) | enum | VersionedSchema | The schema of existing stores, which is only used to migrate them. |
| [`ModelSchemaV2_0_0.SyncServiceState`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Schema/ModelSchemaV2_0_0.swift) | class | – | – |
| [`ModelSchemaV2_0_0.User`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Schema/ModelSchemaV2_0_0.swift) | class | – | – |
| [`ModelSchemaV2_0_1`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Schema/ModelSchemaV2_0_1.swift) | enum | VersionedSchema | The schema of existing stores before the exercises of strength training were added, which is only used to migrate them. |
| [`ModelSchemaV2_0_1.SyncServiceMapping`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Schema/ModelSchemaV2_0_1.swift) | class | – | – |
| [`ModelSchemaV2_0_1.Workout`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Schema/ModelSchemaV2_0_1.swift) | class | – | – |
| [`ModelSchemaV2_0_1.WorkoutEvent`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Schema/ModelSchemaV2_0_1.swift) | class | – | – |
| [`ModelSchemaV2_0_1.WorkoutHeartRateDataSample`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Schema/ModelSchemaV2_0_1.swift) | class | – | – |
| [`ModelSchemaV2_0_1.WorkoutPause`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Schema/ModelSchemaV2_0_1.swift) | class | – | – |
| [`ModelSchemaV2_0_1.WorkoutRouteDataSample`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Schema/ModelSchemaV2_0_1.swift) | class | – | – |
| [`ModelSchemaV2_0_2`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Schema/ModelSchemaV2_0_2.swift) | enum | VersionedSchema | Adds the exercises of strength training workouts to Workout. |
| [`RawSyncServiceMapping`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Raw/RawSyncServiceMapping.swift) | struct | Codable, Equatable, Sendable, SyncServiceMappingProtocol | – |
| [`RawSyncServiceState`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Raw/RawSyncServiceState.swift) | struct | – | – |
| [`RawUser`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Raw/RawUser.swift) | struct | UserProtocol, Sendable | – |
| [`RawWorkout`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Raw/RawWorkout.swift) | struct | Codable, Sendable, WorkoutProtocol | – |
| [`RawWorkout.CodingKeys`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Raw/RawWorkout.swift) | enum | String, CodingKey | – |
| [`RawWorkoutEvent`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Raw/RawWorkoutEvent.swift) | struct | Codable, Sendable, WorkoutEventProtocol | – |
| [`RawWorkoutHeartRateDataSample`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Raw/RawWorkoutHeartRateDataSample.swift) | struct | Codable, Sendable, WorkoutHeartRateDataSampleProtocol | – |
| [`RawWorkoutPause`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Raw/RawWorkoutPause.swift) | struct | Codable, Sendable, WorkoutPauseProtocol | – |
| [`RawWorkoutRouteDataSample`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Raw/RawWorkoutRouteDataSample.swift) | struct | Codable, Sendable, WorkoutRouteDataSampleProtocol | – |
| [`Sex`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Helper/Sex.swift) | enum | String, CaseIterable, Codable, CustomDebugStringConvertible, CustomStringConvertible, Hashable, Sendable | – |
| [`StrengthExercise`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Helper/StrengthExercise.swift) | struct | Codable, Hashable, Identifiable, Sendable | An exercise of a strength training workout with the sets done of it, in the order they were done. |
| [`StrengthExerciseType`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Helper/StrengthExercise.swift) | enum | CaseIterable, Codable, CustomStringConvertible, Hashable, RawRepresentable, Sendable | The kind of a strength training exercise, either one of the common exercises or one named by the user. |
| [`StrengthMuscleGroup`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Helper/StrengthExercise.swift) | enum | CaseIterable, Hashable, Identifiable, Sendable | The muscle group an exercise mainly trains, used to group the exercises. |
| [`StrengthSet`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Helper/StrengthExercise.swift) | struct | Codable, Hashable, Identifiable, Sendable | A set of a strength training exercise. |
| [`SyncServiceMapping`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/SyncServiceMapping.swift) | class | SyncServiceMappingProtocol | – |
| [`SyncServiceMappingProtocol`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Protocol/SyncServiceMappingProtocol.swift) | protocol | Equatable | – |
| [`SyncServiceState`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/SyncServiceState.swift) | class | – | – |
| [`User`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/User.swift) | class | UserProtocol | – |
| [`UserProtocol`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Protocol/UserProtocol.swift) | protocol | Equatable | – |
| [`Workout`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Workout.swift) | class | WorkoutProtocol | – |
| [`WorkoutEvent`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/WorkoutEvent.swift) | class | WorkoutEventProtocol | – |
| [`WorkoutEventProtocol`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Protocol/WorkoutEventProtocol.swift) | protocol | Equatable | – |
| [`WorkoutEventType`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Helper/WorkoutEventType.swift) | enum | Codable, CustomDebugStringConvertible, Hashable, RawRepresentable, Sendable | – |
| [`WorkoutHeartRateDataSample`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/WorkoutHeartRateDataSample.swift) | class | WorkoutHeartRateDataSampleProtocol | – |
| [`WorkoutHeartRateDataSampleProtocol`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Protocol/WorkoutHeartRateDataSampleProtocol.swift) | protocol | Equatable | – |
| [`WorkoutPause`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/WorkoutPause.swift) | class | WorkoutPauseProtocol | – |
| [`WorkoutPauseProtocol`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Protocol/WorkoutPauseProtocol.swift) | protocol | Equatable | – |
| [`WorkoutProtocol`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Protocol/WorkoutProtocol.swift) | protocol | Identifiable, Equatable | – |
| [`WorkoutRouteDataSample`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/WorkoutRouteDataSample.swift) | class | WorkoutRouteDataSampleProtocol | – |
| [`WorkoutRouteDataSampleProtocol`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Protocol/WorkoutRouteDataSampleProtocol.swift) | protocol | Equatable | – |
| [`WorkoutSource`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Helper/WorkoutSource.swift) | enum | Codable, Hashable, RawRepresentable, Sendable, CustomStringConvertible | – |
| [`WorkoutSyncStatus`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Helper/WorkoutSyncStatus.swift) | enum | Codable, Hashable, RawRepresentable, Sendable | – |
| [`WorkoutType`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Helper/WorkoutType.swift) | enum | CaseIterable, Codable, CustomDebugStringConvertible, CustomStringConvertible, Hashable, RawRepresentable, Sendable | – |
| [`WorkoutType.JointImpact`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Helper/WorkoutType.swift) | enum | Int, Comparable, Sendable | – |
| [`WorkoutType.RepetitionKind`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model/Helper/WorkoutType.swift) | enum | Sendable | – |
