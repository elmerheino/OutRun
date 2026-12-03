# Settings

The settings and their pages, including backups, Apple Health and units.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class BackupExportModifier["BackupExportModifier"] {
        <<struct>>
        backupService: BackupService
        isPresented: Bool
        pendingBackup: ❨url: URL, message: String❩?
        workoutIds: Set~Workout.ID~?
        type: BackupType
        pendingBackupIsPresented: Binding~Bool~
    }
    class BackupImportModifier["BackupImportModifier"] {
        <<struct>>
        backupService: BackupService
        isPresented: Bool
        pendingRestore: ❨url: URL, message: String❩?
        pendingRestoreIsPresented: Binding~Bool~
    }
    class BackupProcess["BackupProcess"] {
        <<enum>>
        id: UUID
        title: LocalizedStringKey
        message: String
        symbolSystemName: String?
        progress: Float?
        isDismissable: Bool
        case export❨progress: Float❩
        case exportSucceeded
        case exportFailed❨error: Error❩
        case 'import'❨progress: Float❩
        case importSucceeded❨result: BackupService.RestoreBackupResult❩
        case importFailed❨error: Error❩
    }
    class BackupProcessSheetModifier["BackupProcessSheetModifier"] {
        <<struct>>
        process: BackupProcess?
    }
    class BackupService["BackupService"] {
        <<class>>
        core: JoesWorkoutAppCore
        dateFormatStyle
        encoder: JSONEncoder
        decoder: JSONDecoder
        timestampFormatter: DateFormatter
    }
    class BackupService_BackupFile["BackupService.BackupFile"] {
        <<struct>>
        name: String
        data: Data
    }
    class BackupService_BackupWarning["BackupService.BackupWarning"] {
        <<enum>>
        message: String
        case individualFilesWillBeWritten
    }
    class BackupService_RestoreBackupResult["BackupService.RestoreBackupResult"] {
        <<struct>>
        upserted: Int
        skipped: Int
        failed: Int
        total: Int
        zero: BackupService.RestoreBackupResult
    }
    class BackupService_RestoreBatch["BackupService.RestoreBatch"] {
        <<struct>>
        size
        core: JoesWorkoutAppCore
        itemCount: Int
        continuation: ProgressStream.Continuation
        result
        pendingWorkouts: [RawWorkout]
        addedItemCount
    }
    class BackupService_RestoreWarning["BackupService.RestoreWarning"] {
        <<enum>>
        message: String
        case gpxWillAlwaysAddNewWorkouts
        case notAllFilesAreImportable
    }
    class BackupService_WorkoutExtractionError["BackupService.WorkoutExtractionError"] {
        <<struct>>
    }
    class BackupServiceError["BackupServiceError"] {
        <<enum>>
        errorDescription: String?
        case backupNotReadable
        case noDataToBackUp
        case couldNotEncodeData
        case unsupportedFile
    }
    class BackupSettingsScene["BackupSettingsScene"] {
        <<struct>>
        process: BackupProcess?
        pickBackupLocation: Bool
        pickBackupToRestore: Bool
        processInProgress: Bool
    }
    class BackupType["BackupType"] {
        <<enum>>
        id: Int
        fileExtension: String
        useZipCompression: Bool
        titleKey: LocalizedStringKey
        exportableCases: [BackupType]
        case model
        case gpx
        case legacy
    }
    class CacheSettingsScene["CacheSettingsScene"] {
        <<struct>>
        cacheSize: Int
        clearCacheError: Error?
    }
    class DirectoryIterator["DirectoryIterator"] {
        <<struct>>
        enumerator: FileManager.DirectoryEnumerator
    }
    class HealthSettingsScene["HealthSettingsScene"] {
        <<struct>>
        core: JoesWorkoutAppCore
        outwardSyncDate: Date?
        inwardSyncDate: Date?
    }
    class HealthSyncModeOptionView["HealthSyncModeOptionView"] {
        <<struct>>
        titleKey: LocalizedStringKey
        imageName: String
        messageKey: LocalizedStringKey
    }
    class ProfileScene["ProfileScene"] {
        <<struct>>
        core: JoesWorkoutAppCore
        dismiss
        name: String
        weight: Measurement~UnitMass~?
        birthdate: Date?
        sex: Sex?
        error: Error?
    }
    class RecordingSettingsScene["RecordingSettingsScene"] {
        <<struct>>
        recorder: WorkoutRecorder
        locale
        smallDistanceUnit: UnitLength
    }
    class SettingsOpenURLButton["SettingsOpenURLButton"] {
        <<struct>>
        openURL
        label: ❨❩ → Label
    }
    class SettingsPageRoute["SettingsPageRoute"] {
        <<enum>>
        case appleHealth
        case backup
        case cache
        case profile
        case recording
        case tipJar
        case units
    }
    class SettingsRoute["SettingsRoute"] {
        <<struct>>
    }
    class SettingsRoutingScope["SettingsRoutingScope"] {
        <<struct>>
    }
    class SettingsRowLabel["SettingsRowLabel"] {
        <<struct>>
        fontContext
        icon: ❨❩ → IconView
        iconBackgroundSize: CGFloat
    }
    class SettingsScene["SettingsScene"] {
        <<struct>>
        core: JoesWorkoutAppCore
        node: RouterNode
        dismiss
        workouts: [Workout]
        confirmReset: Bool
        confirmLogExport: Bool
        isPreparingLogExport: Bool
        resetError: Error?
        version: String
        databaseSize: Int
        healthSyncService: HealthSyncService?
    }
    class TipJarService["TipJarService"] {
        <<class>>
        logger
    }
    class TipJarSettingsScene["TipJarSettingsScene"] {
        <<struct>>
        showThankYou: Bool
        purchaseError: Error?
        tipImageSize: CGFloat
    }
    class TipProduct["TipProduct"] {
        <<enum>>
        id: String
        systemImage: String
        case small
        case medium
        case large
    }
    class UnitSettingsScene["UnitSettingsScene"] {
        <<struct>>
        userPreferences: UserPreferences
    }
    class RouteCluster_ID["RouteCluster.ID"] {
        <<Dashboard>>
    }
    class JoesWorkoutAppCore["JoesWorkoutAppCore"] {
        <<Core>>
    }
    class RawWorkout["RawWorkout"] {
        <<Core: model>>
    }
    class Sex["Sex"] {
        <<Core: model>>
    }
    class WorkoutRecorder["WorkoutRecorder"] {
        <<Core: recording>>
    }
    class Workout["Workout"] {
        <<Core: model>>
    }
    class HealthSyncService["HealthSyncService"] {
        <<Core: sync>>
    }
    class UserPreferences["UserPreferences"] {
        <<Core: preferences>>
    }
    BackupExportModifier --> BackupService : backupService
    BackupExportModifier --> RouteCluster_ID : workoutIds
    BackupExportModifier --> BackupType : type
    BackupImportModifier --> BackupService : backupService
    BackupProcessSheetModifier --> BackupProcess : process
    BackupService --> JoesWorkoutAppCore : core
    BackupService *-- BackupService_BackupFile
    BackupService *-- BackupService_BackupWarning
    BackupService *-- BackupService_RestoreBackupResult
    BackupService_RestoreBatch --> JoesWorkoutAppCore : core
    BackupService_RestoreBatch --> RawWorkout : pendingWorkouts
    BackupService *-- BackupService_RestoreBatch
    BackupService *-- BackupService_RestoreWarning
    BackupService *-- BackupService_WorkoutExtractionError
    BackupSettingsScene --> BackupProcess : process
    HealthSettingsScene --> JoesWorkoutAppCore : core
    ProfileScene --> JoesWorkoutAppCore : core
    ProfileScene --> Sex : sex
    RecordingSettingsScene --> WorkoutRecorder : recorder
    SettingsScene --> JoesWorkoutAppCore : core
    SettingsScene --> Workout : workouts
    SettingsScene --> HealthSyncService : healthSyncService
    UnitSettingsScene --> UserPreferences : userPreferences
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`BackupExportModifier`](../../App/Features/Settings/Pages/Backup/BackupExportModifier.swift) | struct | ViewModifier | – |
| [`BackupImportModifier`](../../App/Features/Settings/Pages/Backup/BackupImportModifier.swift) | struct | ViewModifier | – |
| [`BackupProcess`](../../App/Features/Settings/Pages/Backup/BackupProcess.swift) | enum | Equatable, Identifiable | – |
| [`BackupProcessSheetModifier`](../../App/Features/Settings/Pages/Backup/BackupProcessSheetModifier.swift) | struct | ViewModifier | – |
| [`BackupService`](../../App/Features/Settings/Pages/Backup/BackupService.swift) | class | – | – |
| [`BackupService.BackupFile`](../../App/Features/Settings/Pages/Backup/BackupService.swift) | struct | Sendable | – |
| [`BackupService.BackupWarning`](../../App/Features/Settings/Pages/Backup/BackupService.swift) | enum | Hashable, Sendable, CaseIterable | – |
| [`BackupService.RestoreBackupResult`](../../App/Features/Settings/Pages/Backup/BackupService.swift) | struct | Hashable, Sendable, AdditiveArithmetic | – |
| [`BackupService.RestoreBatch`](../../App/Features/Settings/Pages/Backup/BackupService.swift) | struct | – | Collects decoded workouts to upsert them in batches, which reduces the number of saves. |
| [`BackupService.RestoreWarning`](../../App/Features/Settings/Pages/Backup/BackupService.swift) | enum | Hashable, Sendable, CaseIterable | – |
| [`BackupService.WorkoutExtractionError`](../../App/Features/Settings/Pages/Backup/BackupService.swift) | struct | Error | – |
| [`BackupServiceError`](../../App/Features/Settings/Pages/Backup/BackupServiceError.swift) | enum | LocalizedError | – |
| [`BackupSettingsScene`](../../App/Features/Settings/Pages/Backup/BackupSettingsScene.swift) | struct | View | – |
| [`BackupType`](../../App/Features/Settings/Pages/Backup/BackupType.swift) | enum | String, CaseIterable, Sendable, Identifiable | – |
| [`CacheSettingsScene`](../../App/Features/Settings/Pages/CacheSettingsScene.swift) | struct | View | – |
| [`DirectoryIterator`](../../App/Features/Settings/Pages/Backup/DirectoryIterator.swift) | struct | Sequence | – |
| [`HealthSettingsScene`](../../App/Features/Settings/Pages/Health/HealthSettingsScene.swift) | struct | View | – |
| [`HealthSyncModeOptionView`](../../App/Features/Settings/Pages/Health/HealthSyncModeOptionView.swift) | struct | View | – |
| [`ProfileScene`](../../App/Features/Settings/Pages/ProfileScene.swift) | struct | View | – |
| [`RecordingSettingsScene`](../../App/Features/Settings/Pages/RecordingSettingsScene.swift) | struct | View | – |
| [`SettingsOpenURLButton`](../../App/Features/Settings/SettingsOpenURLButton.swift) | struct | View | – |
| [`SettingsPageRoute`](../../App/Features/Settings/Route.swift) | enum | RouteProtocol | – |
| [`SettingsRoute`](../../App/Features/Settings/SettingsRoute.swift) | struct | RouteProtocol | – |
| [`SettingsRoutingScope`](../../App/Features/Settings/SettingsRoutingScope.swift) | struct | RoutingScope | – |
| [`SettingsRowLabel`](../../App/Features/Settings/SettingsRowLabel.swift) | struct | View | – |
| [`SettingsScene`](../../App/Features/Settings/SettingsScene.swift) | struct | View | – |
| [`TipJarService`](../../App/Features/Settings/Pages/TipJar/TipJarService.swift) | class | – | Finishes tip transactions. |
| [`TipJarSettingsScene`](../../App/Features/Settings/Pages/TipJar/TipJarSettingsScene.swift) | struct | View | – |
| [`TipProduct`](../../App/Features/Settings/Pages/TipJar/TipProduct.swift) | enum | String, CaseIterable, Identifiable | The consumable In-App Purchase products offered in the tip jar, ordered by price. |
| [`UnitSettingsScene`](../../App/Features/Settings/Pages/UnitSettingsScene.swift) | struct | View | – |
