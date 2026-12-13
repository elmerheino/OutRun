# Core: recording

Recording a workout with location and altitude data.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class AltitudeService["AltitudeService"] {
        <<class>>
        mode: Mode
        logger
        altimeter
        task: Task~Void, Never~?
        status: Status
        altitude: AltitudeSample?
    }
    class AltitudeService_AltitudeSample["AltitudeService.AltitudeSample"] {
        <<struct>>
        isAbsolute: Bool
        timestamp: Date
        altitude: Double
    }
    class AltitudeService_AltitudeServiceError["AltitudeService.AltitudeServiceError"] {
        <<enum>>
        debugDescription: String
        errorDescription: String?
        case altitudeNotAvailable
        case authorizationMissing
        case authorizationDenied
        case authorizationRestricted
        case unknownAuthorizationStatus
    }
    class AltitudeService_Mode["AltitudeService.Mode"] {
        <<enum>>
        altitudeAvailable: Bool
        debugDescription: String
        case noAlitudeAvailable
        case relativeAltitudeAvailable
        case absoluteAltitudeAvailable
    }
    class AltitudeService_Status["AltitudeService.Status"] {
        <<enum>>
        authorizationSufficient: Bool
        permissionStatus: PermissionStatus
        isCollectingData: Bool
        debugDescription: String
        case initializing
        case missingAuthorization
        case restrictedAuthorization
        case deniedAuthorization
        case idle
        case updatingSince❨Date❩
        case failed❨Error❩
    }
    class BackgroundActor["BackgroundActor"] {
        <<actor>>
        shared
    }
    class LocationService["LocationService"] {
        <<class>>
        logger
        dateFormat
        locationManager: CLLocationManager
        cancellables: Set~AnyCancellable~
        status: Status
        mode: Mode
        location: CLLocation?
    }
    class LocationService_LocationServiceError["LocationService.LocationServiceError"] {
        <<enum>>
        debugDescription: String
        errorDescription: String?
        case authorizationDenied
        case authorizationRestricted
    }
    class LocationService_Mode["LocationService.Mode"] {
        <<enum>>
        allowsBackgroundLocationUpdates: Bool
        distanceFilter: CLLocationDistance
        correspondingStatus: Status
        debugDescription: String
        case idle
        case recording
    }
    class LocationService_Status["LocationService.Status"] {
        <<enum>>
        canTransition: Bool
        isReceivingLocations: Bool
        authorizationSufficient: Bool
        permissionStatus: PermissionStatus
        debugDescription: String
        case initializing
        case missingAuthorization
        case restrictedAuthorization
        case deniedAuthorization
        case idle
        case recording
        case failed❨Error❩
    }
    class StepService["StepService"] {
        <<class>>
        stepsAvailable: Bool
        logger
        pedometer
        task: Task~Void, Never~?
        status: Status
        stepCount: Int?
    }
    class StepService_Status["StepService.Status"] {
        <<enum>>
        authorizationSufficient: Bool
        permissionStatus: PermissionStatus
        isCollectingData: Bool
        debugDescription: String
        case initializing
        case missingAuthorization
        case restrictedAuthorization
        case deniedAuthorization
        case idle
        case updatingSince❨Date❩
        case failed❨Error❩
    }
    class StepService_StepServiceError["StepService.StepServiceError"] {
        <<enum>>
        debugDescription: String
        errorDescription: String?
        case stepsNotAvailable
        case authorizationMissing
        case authorizationDenied
        case authorizationRestricted
        case unknownAuthorizationStatus
    }
    class WorkoutRecorder["WorkoutRecorder"] {
        <<class>>
        logger
        dateFormat
        cancellables
        state: WorkoutRecorderState
        database: Database
        locationService: LocationService
        altitudeService: AltitudeService?
        stepService: StepService?
        neededPermissions: Set~WorkoutRecorderPermission~
        status: Status
        workoutType: WorkoutType
        distance: Measurement~UnitLength~
        duration: DynamicTimeInterval
        energy: Measurement~UnitEnergy~
        … 8 more
    }
    class WorkoutRecorderError["WorkoutRecorderError"] {
        <<enum>>
        debugDescription: String
        errorDescription: String?
        case alreadyRecording
        case inFailedState
        case notInitialized
        case notRecording
        case notPaused
        case alreadyPaused
        case locationAuthorizationInsufficient
        case invalidStatusTransition
    }
    class WorkoutRecorderPermission["WorkoutRecorderPermission"] {
        <<enum>>
        isRequired: Bool
        description: String
        debugDescription: String
        case location
        case motionAndFitness
    }
    class WorkoutRecorderState["WorkoutRecorderState"] {
        <<class>>
        minimumDistance: CLLocationDistance
        minimumTimeDifference: TimeInterval
        maximumTimeDifference: TimeInterval
        minimumAutomaticPauseDuration: TimeInterval
        logger
        userPreferences: UserPreferences
        status: WorkoutRecorderStatus
        user: RawUser
        workoutType: WorkoutType
        distance: Double
        lastResumeDate: Date?
        activeDurationBeforeLastPause: TimeInterval
        workoutIdentifier: UUID?
        lastStartDate: Date?
        … 16 more
    }
    class WorkoutRecorderStatus["WorkoutRecorderStatus"] {
        <<enum>>
        description: String
        debugDescription: String
        isCollectingData: Bool
        isPaused: Bool
        case initializing
        case idle
        case recording
        case paused❨manual: Bool❩
        case failed❨Error❩
    }
    class PermissionStatus["PermissionStatus"] {
        <<Core>>
    }
    class Database["Database"] {
        <<Core: database>>
    }
    class WorkoutType["WorkoutType"] {
        <<Core: model>>
    }
    class DynamicTimeInterval["DynamicTimeInterval"] {
        <<Core: statistics>>
    }
    class StrengthExercise["StrengthExercise"] {
        <<Core: model>>
    }
    class RecordableDataTypes["RecordableDataTypes"] {
        <<Core>>
    }
    class UserPreferences["UserPreferences"] {
        <<Core: preferences>>
    }
    class RawUser["RawUser"] {
        <<Core: model>>
    }
    AltitudeService --> AltitudeService_Mode : mode
    AltitudeService --> AltitudeService_Status : status
    AltitudeService --> AltitudeService_AltitudeSample : altitude
    AltitudeService *-- AltitudeService_AltitudeSample
    AltitudeService *-- AltitudeService_AltitudeServiceError
    AltitudeService *-- AltitudeService_Mode
    AltitudeService_Status --> PermissionStatus : permissionStatus
    AltitudeService *-- AltitudeService_Status
    LocationService --> AltitudeService_Status : status
    LocationService --> AltitudeService_Mode : mode
    LocationService *-- LocationService_LocationServiceError
    LocationService_Mode --> AltitudeService_Status : correspondingStatus
    LocationService *-- LocationService_Mode
    LocationService_Status --> PermissionStatus : permissionStatus
    LocationService *-- LocationService_Status
    StepService --> AltitudeService_Status : status
    StepService_Status --> PermissionStatus : permissionStatus
    StepService *-- StepService_Status
    StepService *-- StepService_StepServiceError
    WorkoutRecorder --> WorkoutRecorderState : state
    WorkoutRecorder --> Database : database
    WorkoutRecorder --> LocationService : locationService
    WorkoutRecorder --> AltitudeService : altitudeService
    WorkoutRecorder --> StepService : stepService
    WorkoutRecorder --> WorkoutRecorderPermission : neededPermissions
    WorkoutRecorder --> AltitudeService_Status : status
    WorkoutRecorder --> WorkoutType : workoutType
    WorkoutRecorder --> DynamicTimeInterval : duration
    WorkoutRecorder --> StrengthExercise : exercises
    WorkoutRecorder --> PermissionStatus : permissionStatuses
    WorkoutRecorder --> RecordableDataTypes : failedDataTypeCollection
    WorkoutRecorderState --> UserPreferences : userPreferences
    WorkoutRecorderState --> WorkoutRecorderStatus : status
    WorkoutRecorderState --> RawUser : user
    WorkoutRecorderState --> WorkoutType : workoutType
    WorkoutRecorderState --> DynamicTimeInterval : activeDuration
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`AltitudeService`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Recording/AltitudeService.swift) | class | – | A class gathering altitude updates. |
| [`AltitudeService.AltitudeSample`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Recording/AltitudeService.swift) | struct | – | – |
| [`AltitudeService.AltitudeServiceError`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Recording/AltitudeService.swift) | enum | LocalizedError, CustomDebugStringConvertible | – |
| [`AltitudeService.Mode`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Recording/AltitudeService.swift) | enum | CustomDebugStringConvertible, Equatable | – |
| [`AltitudeService.Status`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Recording/AltitudeService.swift) | enum | CustomDebugStringConvertible, Equatable | – |
| [`BackgroundActor`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Recording/BackgroundActor.swift) | actor | GlobalActor | – |
| [`LocationService`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Recording/LocationService.swift) | class | NSObject, @MainActor CLLocationManagerDelegate | A class managing authorization to and the gathering of location updates. |
| [`LocationService.LocationServiceError`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Recording/LocationService.swift) | enum | LocalizedError, CustomDebugStringConvertible | – |
| [`LocationService.Mode`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Recording/LocationService.swift) | enum | CustomDebugStringConvertible, Equatable | – |
| [`LocationService.Status`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Recording/LocationService.swift) | enum | CustomDebugStringConvertible, Equatable | – |
| [`StepService`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Recording/StepService.swift) | class | – | A class gathering step data. |
| [`StepService.Status`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Recording/StepService.swift) | enum | CustomDebugStringConvertible, Equatable | – |
| [`StepService.StepServiceError`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Recording/StepService.swift) | enum | LocalizedError, CustomDebugStringConvertible | – |
| [`WorkoutRecorder`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Recording/WorkoutRecorder.swift) | class | – | A class for recording and monitoring the progress of a workout. |
| [`WorkoutRecorderError`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Recording/WorkoutRecorderError.swift) | enum | LocalizedError, Equatable, CustomDebugStringConvertible | – |
| [`WorkoutRecorderPermission`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Recording/WorkoutRecorderPermission.swift) | enum | CaseIterable, Equatable, CustomStringConvertible, CustomDebugStringConvertible, Sendable | – |
| [`WorkoutRecorderState`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Recording/WorkoutRecorderState.swift) | class | – | – |
| [`WorkoutRecorderStatus`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Recording/WorkoutRecorderStatus.swift) | enum | Equatable, CustomStringConvertible, CustomDebugStringConvertible, Sendable | – |
