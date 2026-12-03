# Core: database

Reading and writing the database.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class Database["Database"] {
        <<actor>>
        minimumIndoorWorkoutDuration: TimeInterval
        modelContainer: ModelContainer
        modelExecutor: any ModelExecutor
    }
    class Database_VersionReplacementPolicy["Database.VersionReplacementPolicy"] {
        <<enum>>
        case olderVersions
        case olderAndEqualVersions
        case allVersions
    }
    class DatabaseError["DatabaseError"] {
        <<enum>>
        debugDescription: String
        errorDescription: String?
        case objectNotFound
        case workoutNotFinished
        case workoutAlreadyFinished
        case userAlreadyPresent
    }
    Database *-- Database_VersionReplacementPolicy
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`Database`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Data/Database.swift) | actor | ModelActor | – |
| [`Database.VersionReplacementPolicy`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Data/Database.swift) | enum | – | – |
| [`DatabaseError`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Data/DatabaseError.swift) | enum | LocalizedError, CustomDebugStringConvertible | – |
