# Strength training

Entering and showing the exercises, sets, repetitions and weights of a gym workout.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class StrengthExerciseList["StrengthExerciseList"] {
        <<struct>>
        locale
        exercises: [StrengthExercise]
        weightUnit: UnitMass
    }
    class StrengthExercisePicker["StrengthExercisePicker"] {
        <<struct>>
        dismiss
        customExercises: [StrengthExerciseType]
        onSelect: ❨StrengthExerciseType❩ → Void
        trimmedSearchText: String
        newExerciseName: String?
    }
    class StrengthExercisesFormSections["StrengthExercisesFormSections"] {
        <<struct>>
        locale
        isPickerPresented: Bool
        exercises: [StrengthExercise]
        previousExercises: [StrengthExercise]
        currentBodyweight: Double?
        isRecording: Bool
        weightUnit: UnitMass
        customExercises: [StrengthExerciseType]
    }
    class StrengthRecordingView["StrengthRecordingView"] {
        <<struct>>
        locale
        recorder: WorkoutRecorder
        recentStrengthWorkouts: [Workout]
        duration: WorkoutMetric.ValueRepresentation
        buttons: ❨❩ → Buttons
        exercises: Binding~[StrengthExercise]~
        doneExercises: [StrengthExercise]
    }
    class StrengthSetFormatter["StrengthSetFormatter"] {
        <<enum>>
    }
    class StrengthExercise["StrengthExercise"] {
        <<Core: model>>
    }
    class StrengthExerciseType["StrengthExerciseType"] {
        <<Core: model>>
    }
    class WorkoutRecorder["WorkoutRecorder"] {
        <<Core: recording>>
    }
    class Workout["Workout"] {
        <<Core: model>>
    }
    class WorkoutMetric_ValueRepresentation["WorkoutMetric.ValueRepresentation"] {
        <<Core: statistics>>
    }
    StrengthExerciseList --> StrengthExercise : exercises
    StrengthExercisePicker --> StrengthExerciseType : customExercises
    StrengthExercisesFormSections --> StrengthExercise : exercises
    StrengthExercisesFormSections --> StrengthExerciseType : customExercises
    StrengthRecordingView --> WorkoutRecorder : recorder
    StrengthRecordingView --> Workout : recentStrengthWorkouts
    StrengthRecordingView --> WorkoutMetric_ValueRepresentation : duration
    StrengthRecordingView --> StrengthExercise : exercises
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`StrengthExerciseList`](../../App/Features/StrengthTraining/StrengthExerciseList.swift) | struct | View | Lists the exercises of a strength training workout with their sets and the estimated one repetition maximum. |
| [`StrengthExercisePicker`](../../App/Features/StrengthTraining/StrengthExercisePicker.swift) | struct | View | Lets the user choose an exercise from the common exercises grouped by muscle group, from the exercises they named before, or name a new one by searching for it. |
| [`StrengthExercisesFormSections`](../../App/Features/StrengthTraining/StrengthExercisesFormSections.swift) | struct | View | The sections of the workout form to enter the exercises of a strength training workout, one section per exercise with a row per set, followed by a section to add another exercise. |
| [`StrengthRecordingView`](../../App/Features/StrengthTraining/StrengthRecordingView.swift) | struct | View | Shown instead of the map while a strength training workout is recorded: the duration, sets, volume, rest since the last set and energy at the top, then the exercises, to which sets are added and marked as done as they are finished, and the buttons to pause and end the workout at the bottom. |
| [`StrengthSetFormatter`](../../App/Features/StrengthTraining/StrengthExerciseList.swift) | enum | – | Formats the sets of strength training exercises, such as "8 × 80 kg". |
