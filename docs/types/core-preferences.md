# Core: preferences

The user's preferences.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class UserPreferenceKeys["UserPreferenceKeys"] {
        <<enum>>
        distanceUnit
        altitudeUnit
        speedUnit
        energyUnit
        weightUnit
        defaultWorkoutType
        requiredGPSAccuracy
        calculateRollingSpeed
        pauseAutomatically
    }
    class UserPreferences["UserPreferences"] {
        <<class>>
        preferences: RawPreferences
        distanceUnit: UnitLength?
        altitudeUnit: UnitLength?
        speedUnit: UnitSpeed?
        energyUnit: UnitEnergy?
        weightUnit: UnitMass?
        supportedDistanceUnits: [UnitLength]
        supportedAltitudeUnits: [UnitLength]
        supportedSpeedUnits: [UnitSpeed]
        supportedEnergyUnits: [UnitEnergy]
        supportedWeightUnits: [UnitMass]
        defaultWorkoutType: WorkoutType?
        requiredGPSAccuracy: CLLocationAccuracy
        defaultGPSAccuracy: CLLocationAccuracy
        … 3 more
    }
    class WorkoutType["WorkoutType"] {
        <<Core: model>>
    }
    UserPreferences --> WorkoutType : defaultWorkoutType
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`UserPreferenceKeys`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/UserPreferences/UserPreferenceKeys.swift) | enum | – | A collection of preference keys saved to the user object. |
| [`UserPreferences`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/UserPreferences/UserPreferences.swift) | class | – | An observable class that handels the bare preference dictionary of a UserProtocol object. |
