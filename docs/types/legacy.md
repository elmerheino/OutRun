# Legacy migration

Reading the data of the app's first major version and converting it.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class LegacyBackup["LegacyBackup"] {
        <<struct>>
        date: Date
        version: String
        workoutData: [W]
    }
    class LegacyBackupError["LegacyBackupError"] {
        <<enum>>
        errorDescription: String?
        case corruptedData
        case missingVersion
        case invalidVersion
    }
    class LegacyBackupHelper["LegacyBackupHelper"] {
        <<enum>>
    }
    class LegacyBackupVersion["LegacyBackupVersion"] {
        <<enum>>
        case versionOne
        case versionTwo
        case versionThree
    }
    class LegacyDatabase["LegacyDatabase"] {
        <<class>>
        dataStack: DataStack
        storage: SQLiteStore
    }
    class LegacyDataModel["LegacyDataModel"] {
        <<protocol>>
        identifier: String
        schema: CoreStoreSchema
        mappingProvider: CustomSchemaMappingProvider?
        migrationChain: [any LegacyDataModel.Type]
    }
    class LegacyDataModelV1["LegacyDataModelV1"] {
        <<enum>>
        identifier
        schema
        mappingProvider: CustomSchemaMappingProvider?
        migrationChain: [any LegacyDataModel.Type]
    }
    class LegacyDataModelV1_RouteDataSample["LegacyDataModelV1.RouteDataSample"] {
        <<class>>
        identifier
        id
        timestamp
        latitude
        longitude
        altitude
        speed
        direction
        workout
    }
    class LegacyDataModelV1_Workout["LegacyDataModelV1.Workout"] {
        <<class>>
        identifier
        uuid
        workoutType
        startDate
        endDate
        dayIdentifier
        distance
        burnedEnergy
        healthKitUUID
        routeDataSamples
    }
    class LegacyDataModelV2["LegacyDataModelV2"] {
        <<enum>>
        identifier
        schema
        mappingProvider: CustomSchemaMappingProvider?
        migrationChain: [any LegacyDataModel.Type]
    }
    class LegacyDataModelV2_RouteDataSample["LegacyDataModelV2.RouteDataSample"] {
        <<class>>
        identifier
        uuid
        timestamp
        latitude
        longitude
        altitude
        horizontalAccuracy
        verticalAccuracy
        speed
        direction
        workout
    }
    class LegacyDataModelV2_Workout["LegacyDataModelV2.Workout"] {
        <<class>>
        identifier
        uuid
        workoutType
        distance
        startDate
        endDate
        dayIdentifier
        isRace
        comment
        isUserModified
        burnedEnergy
        healthKitUUID
        routeDataSamples
    }
    class LegacyDataModelV3["LegacyDataModelV3"] {
        <<enum>>
        identifier
        schema
        mappingProvider: CustomSchemaMappingProvider?
        migrationChain: [any LegacyDataModel.Type]
    }
    class LegacyDataModelV3_DataModelValueGetters["LegacyDataModelV3.DataModelValueGetters"] {
        <<enum>>
    }
    class LegacyDataModelV3_Event["LegacyDataModelV3.Event"] {
        <<class>>
        identifier
        uuid
        title
        comment
        startDate
        endDate
        workouts
    }
    class LegacyDataModelV3_Workout["LegacyDataModelV3.Workout"] {
        <<class>>
        identifier
        uuid
        workoutType
        distance
        steps
        startDate
        endDate
        burnedEnergy
        isRace
        comment
        isUserModified
        healthKitUUID
        ascendingAltitude
        descendingAltitude
        … 7 more
    }
    class LegacyDataModelV3_WorkoutEvent["LegacyDataModelV3.WorkoutEvent"] {
        <<class>>
        identifier
        uuid
        eventType
        startDate
        endDate
        duration
        workout
    }
    class LegacyDataModelV3_WorkoutHeartRateDataSample["LegacyDataModelV3.WorkoutHeartRateDataSample"] {
        <<class>>
        identifier
        uuid
        heartRate
        timestamp
        workout
    }
    class LegacyDataModelV3_WorkoutRouteDataSample["LegacyDataModelV3.WorkoutRouteDataSample"] {
        <<class>>
        identifier
        uuid
        timestamp
        latitude
        longitude
        altitude
        horizontalAccuracy
        verticalAccuracy
        speed
        direction
        workout
    }
    class LegacyMigrationError["LegacyMigrationError"] {
        <<enum>>
        errorDescription: String?
        case unreadableWorkout
    }
    class LegacyMigrationHelper["LegacyMigrationHelper"] {
        <<enum>>
        defaultLegacyStorageFileName: String
        logger
        legacyExportsToHealth: Bool
        legacyImportsFromHealth: Bool
        isLegacyMigrationAppropriate: Bool
        legacyHealthSyncEnabled: Bool
    }
    class LegacyMigrationProgressView["LegacyMigrationProgressView"] {
        <<struct>>
        status: Status
        showMigrationExplanation: Bool
    }
    class LegacyMigrationProgressView_Status["LegacyMigrationProgressView.Status"] {
        <<enum>>
        progress: Float
        estimatedEnd: Date?
        case running❨progress: Float, estimatedEnd: Date?❩
        case done
    }
    class LegacyMigrationView["LegacyMigrationView"] {
        <<struct>>
        core: JoesWorkoutAppCore
        namespace
        draft: SetupProfileDraft
        prefilledDraft: Bool
        savingProfile: Bool
        acceptedTermsOfService: Bool
        acceptedPrivacyPolicy: Bool
        legalAcceptanceDate: Date?
        presentedLegalDocument: LegalDocument?
        status: LegacyMigrationProgressView.Status
        error: Error?
        showsHealthPage: Bool
        continueHealthSync: Bool?
        healthRequestError: Error?
        … 7 more
    }
    class LegacyMigrationView_Page["LegacyMigrationView.Page"] {
        <<enum>>
        titleKey: LocalizedStringKey
        messageKey: LocalizedStringKey
        systemImage: String
        case update
        case legal
        case newLook
        case performance
        case privacy
        case profile
        case appleHealth
        case done
    }
    class LegacyRawDataModelV1["LegacyRawDataModelV1"] {
        <<enum>>
    }
    class LegacyRawDataModelV1_RouteDataSample["LegacyRawDataModelV1.RouteDataSample"] {
        <<struct>>
        uuid: UUID?
        timestamp: Date
        latitude: Double
        longitude: Double
        altitude: Double
        speed: Double
        direction: Double
    }
    class LegacyRawDataModelV1_Workout["LegacyRawDataModelV1.Workout"] {
        <<struct>>
        uuid: UUID?
        workoutType: Int
        startDate: Date
        endDate: Date
        distance: Double
        burnedEnergy: Double
        healthKitUUID: UUID?
        locations: [RouteDataSample]
    }
    class LegacyRawDataModelV2["LegacyRawDataModelV2"] {
        <<enum>>
    }
    class LegacyRawDataModelV2_RouteDataSample["LegacyRawDataModelV2.RouteDataSample"] {
        <<struct>>
        uuid: UUID?
        timestamp: Date
        latitude: Double
        longitude: Double
        altitude: Double
        horizontalAccuracy: Double
        verticalAccuracy: Double
        speed: Double
        direction: Double
    }
    class LegacyRawDataModelV2_Workout["LegacyRawDataModelV2.Workout"] {
        <<struct>>
        uuid: UUID?
        workoutType: Int
        startDate: Date
        endDate: Date
        distance: Double
        isRace: Bool
        isUserModified: Bool
        comment: String?
        burnedEnergy: Double
        healthKitUUID: UUID?
        locations: [RouteDataSample]
    }
    class LegacyRawDataModelV3["LegacyRawDataModelV3"] {
        <<enum>>
    }
    class LegacyRawDataModelV3_Event["LegacyRawDataModelV3.Event"] {
        <<struct>>
        uuid: UUID?
        title: String
        comment: String?
        startDate: Date?
        endDate: Date?
        workouts: [UUID]
    }
    class LegacyRawDataModelV3_Workout["LegacyRawDataModelV3.Workout"] {
        <<struct>>
        uuid: UUID?
        workoutType: Int
        startDate: Date
        endDate: Date
        distance: Double
        steps: Int?
        isRace: Bool
        isUserModified: Bool
        comment: String?
        burnedEnergy: Double?
        healthKitUUID: UUID?
        workoutEvents: [WorkoutEvent]
        locations: [WorkoutRouteDataSample]
        heartRates: [WorkoutHeartRateDataSample]
    }
    class LegacyRawDataModelV3_WorkoutEvent["LegacyRawDataModelV3.WorkoutEvent"] {
        <<struct>>
        uuid: UUID?
        eventType: Int
        startDate: Date
        endDate: Date
    }
    class LegacyRawDataModelV3_WorkoutHeartRateDataSample["LegacyRawDataModelV3.WorkoutHeartRateDataSample"] {
        <<struct>>
        uuid: UUID?
        heartRate: Double
        timestamp: Date
    }
    class LegacyRawDataModelV3_WorkoutRouteDataSample["LegacyRawDataModelV3.WorkoutRouteDataSample"] {
        <<struct>>
        uuid: UUID?
        timestamp: Date
        latitude: Double
        longitude: Double
        altitude: Double
        horizontalAccuracy: Double
        verticalAccuracy: Double
        speed: Double
        direction: Double
    }
    class LegacyWorkoutEventType["LegacyWorkoutEventType"] {
        <<enum>>
        case pause
        case autoPause
        case resume
        case autoResume
        case lap
        case marker
        case segment
        case unknown
    }
    class JoesWorkoutAppCore["JoesWorkoutAppCore"] {
        <<Core>>
    }
    class SetupProfileDraft["SetupProfileDraft"] {
        <<Setup>>
    }
    class LegalDocument["LegalDocument"] {
        <<Legal documents>>
    }
    class HealthSyncService["HealthSyncService"] {
        <<Core: sync>>
    }
    class WorkoutEvent["WorkoutEvent"] {
        <<Core: model>>
    }
    class WorkoutRouteDataSample["WorkoutRouteDataSample"] {
        <<Core: model>>
    }
    class WorkoutHeartRateDataSample["WorkoutHeartRateDataSample"] {
        <<Core: model>>
    }
    LegacyDataModelV1 ..|> LegacyDataModel
    LegacyDataModelV1 *-- LegacyDataModelV1_RouteDataSample
    LegacyDataModelV1 *-- LegacyDataModelV1_Workout
    LegacyDataModelV2 ..|> LegacyDataModel
    LegacyDataModelV2 *-- LegacyDataModelV2_RouteDataSample
    LegacyDataModelV2 *-- LegacyDataModelV2_Workout
    LegacyDataModelV3 ..|> LegacyDataModel
    LegacyDataModelV3 *-- LegacyDataModelV3_DataModelValueGetters
    LegacyDataModelV3 *-- LegacyDataModelV3_Event
    LegacyDataModelV3 *-- LegacyDataModelV3_Workout
    LegacyDataModelV3 *-- LegacyDataModelV3_WorkoutEvent
    LegacyDataModelV3 *-- LegacyDataModelV3_WorkoutHeartRateDataSample
    LegacyDataModelV3 *-- LegacyDataModelV3_WorkoutRouteDataSample
    LegacyMigrationProgressView --> LegacyMigrationProgressView_Status : status
    LegacyMigrationProgressView *-- LegacyMigrationProgressView_Status
    LegacyMigrationView --> JoesWorkoutAppCore : core
    LegacyMigrationView --> SetupProfileDraft : draft
    LegacyMigrationView --> LegalDocument : presentedLegalDocument
    LegacyMigrationView --> LegacyMigrationProgressView_Status : status
    LegacyMigrationView --> LegacyMigrationView_Page : pages
    LegacyMigrationView --> HealthSyncService : healthSyncService
    LegacyMigrationView *-- LegacyMigrationView_Page
    LegacyRawDataModelV1 *-- LegacyRawDataModelV1_RouteDataSample
    LegacyRawDataModelV1_Workout --> LegacyDataModelV1_RouteDataSample : locations
    LegacyRawDataModelV1 *-- LegacyRawDataModelV1_Workout
    LegacyRawDataModelV2 *-- LegacyRawDataModelV2_RouteDataSample
    LegacyRawDataModelV2_Workout --> LegacyDataModelV1_RouteDataSample : locations
    LegacyRawDataModelV2 *-- LegacyRawDataModelV2_Workout
    LegacyRawDataModelV3 *-- LegacyRawDataModelV3_Event
    LegacyRawDataModelV3_Workout --> WorkoutEvent : workoutEvents
    LegacyRawDataModelV3_Workout --> WorkoutRouteDataSample : locations
    LegacyRawDataModelV3_Workout --> WorkoutHeartRateDataSample : heartRates
    LegacyRawDataModelV3 *-- LegacyRawDataModelV3_Workout
    LegacyRawDataModelV3 *-- LegacyRawDataModelV3_WorkoutEvent
    LegacyRawDataModelV3 *-- LegacyRawDataModelV3_WorkoutHeartRateDataSample
    LegacyRawDataModelV3 *-- LegacyRawDataModelV3_WorkoutRouteDataSample
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`LegacyBackup`](../../App/Features/Legacy/Backup/LegacyBackup.swift) | struct | Codable | – |
| [`LegacyBackupError`](../../App/Features/Legacy/Backup/LegacyBackupError.swift) | enum | LocalizedError | – |
| [`LegacyBackupHelper`](../../App/Features/Legacy/Backup/LegacyBackupHelper.swift) | enum | – | – |
| [`LegacyBackupVersion`](../../App/Features/Legacy/Backup/LegacyBackupVersion.swift) | enum | String | – |
| [`LegacyDatabase`](../../App/Features/Legacy/LegacyDatabase.swift) | class | – | A structure holding static instances and methods for database management and manipulation |
| [`LegacyDataModel`](../../App/Features/Legacy/DataModels/LegacyDataModel.swift) | protocol | Sendable | A protocol used to define data models for the data base this application saves workouts in. |
| [`LegacyDataModelV1`](../../App/Features/Legacy/DataModels/LegacyDataModelV1.swift) | enum | LegacyDataModel | – |
| [`LegacyDataModelV1.RouteDataSample`](../../App/Features/Legacy/DataModels/LegacyDataModelV1.swift) | class | CoreStoreObject | – |
| [`LegacyDataModelV1.Workout`](../../App/Features/Legacy/DataModels/LegacyDataModelV1.swift) | class | CoreStoreObject | – |
| [`LegacyDataModelV2`](../../App/Features/Legacy/DataModels/LegacyDataModelV2.swift) | enum | LegacyDataModel | – |
| [`LegacyDataModelV2.RouteDataSample`](../../App/Features/Legacy/DataModels/LegacyDataModelV2.swift) | class | CoreStoreObject | – |
| [`LegacyDataModelV2.Workout`](../../App/Features/Legacy/DataModels/LegacyDataModelV2.swift) | class | CoreStoreObject | – |
| [`LegacyDataModelV3`](../../App/Features/Legacy/DataModels/LegacyDataModelV3.swift) | enum | LegacyDataModel | – |
| [`LegacyDataModelV3.DataModelValueGetters`](../../App/Features/Legacy/DataModels/LegacyDataModelV3.swift) | enum | – | – |
| [`LegacyDataModelV3.Event`](../../App/Features/Legacy/DataModels/LegacyDataModelV3.swift) | class | CoreStoreObject | – |
| [`LegacyDataModelV3.Workout`](../../App/Features/Legacy/DataModels/LegacyDataModelV3.swift) | class | CoreStoreObject | – |
| [`LegacyDataModelV3.WorkoutEvent`](../../App/Features/Legacy/DataModels/LegacyDataModelV3.swift) | class | CoreStoreObject | – |
| [`LegacyDataModelV3.WorkoutHeartRateDataSample`](../../App/Features/Legacy/DataModels/LegacyDataModelV3.swift) | class | CoreStoreObject | – |
| [`LegacyDataModelV3.WorkoutRouteDataSample`](../../App/Features/Legacy/DataModels/LegacyDataModelV3.swift) | class | CoreStoreObject | – |
| [`LegacyMigrationError`](../../App/Features/Legacy/LegacyMigrationError.swift) | enum | LocalizedError | – |
| [`LegacyMigrationHelper`](../../App/Features/Legacy/LegacyMigrationHelper.swift) | enum | – | – |
| [`LegacyMigrationProgressView`](../../App/Features/Legacy/LegacyMigrationProgressView.swift) | struct | View | – |
| [`LegacyMigrationProgressView.Status`](../../App/Features/Legacy/LegacyMigrationProgressView.swift) | enum | Hashable | – |
| [`LegacyMigrationView`](../../App/Features/Legacy/LegacyMigrationView.swift) | struct | View | – |
| [`LegacyMigrationView.Page`](../../App/Features/Legacy/LegacyMigrationView.swift) | enum | Hashable, CaseIterable | – |
| [`LegacyRawDataModelV1`](../../App/Features/Legacy/RawDataModels/LegacyRawDataModelV1.swift) | enum | – | – |
| [`LegacyRawDataModelV1.RouteDataSample`](../../App/Features/Legacy/RawDataModels/LegacyRawDataModelV1.swift) | struct | Codable | – |
| [`LegacyRawDataModelV1.Workout`](../../App/Features/Legacy/RawDataModels/LegacyRawDataModelV1.swift) | struct | Codable | – |
| [`LegacyRawDataModelV2`](../../App/Features/Legacy/RawDataModels/LegacyRawDataModelV2.swift) | enum | – | – |
| [`LegacyRawDataModelV2.RouteDataSample`](../../App/Features/Legacy/RawDataModels/LegacyRawDataModelV2.swift) | struct | Codable | – |
| [`LegacyRawDataModelV2.Workout`](../../App/Features/Legacy/RawDataModels/LegacyRawDataModelV2.swift) | struct | Codable | – |
| [`LegacyRawDataModelV3`](../../App/Features/Legacy/RawDataModels/LegacyRawDataModelV3.swift) | enum | – | – |
| [`LegacyRawDataModelV3.Event`](../../App/Features/Legacy/RawDataModels/LegacyRawDataModelV3.swift) | struct | Codable | – |
| [`LegacyRawDataModelV3.Workout`](../../App/Features/Legacy/RawDataModels/LegacyRawDataModelV3.swift) | struct | Codable | – |
| [`LegacyRawDataModelV3.WorkoutEvent`](../../App/Features/Legacy/RawDataModels/LegacyRawDataModelV3.swift) | struct | Codable | – |
| [`LegacyRawDataModelV3.WorkoutHeartRateDataSample`](../../App/Features/Legacy/RawDataModels/LegacyRawDataModelV3.swift) | struct | Codable | – |
| [`LegacyRawDataModelV3.WorkoutRouteDataSample`](../../App/Features/Legacy/RawDataModels/LegacyRawDataModelV3.swift) | struct | Codable | – |
| [`LegacyWorkoutEventType`](../../App/Features/Legacy/LegacyWorkoutEventType.swift) | enum | Int | – |
