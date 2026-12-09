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
        weightUnit: UnitMass
        customExercises: [StrengthExerciseType]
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
    StrengthExerciseList --> StrengthExercise : exercises
    StrengthExercisePicker --> StrengthExerciseType : customExercises
    StrengthExercisesFormSections --> StrengthExercise : exercises
    StrengthExercisesFormSections --> StrengthExerciseType : customExercises
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`StrengthExerciseList`](../../App/Features/StrengthTraining/StrengthExerciseList.swift) | struct | View | Lists the exercises of a strength training workout with their sets and the estimated one repetition maximum. |
| [`StrengthExercisePicker`](../../App/Features/StrengthTraining/StrengthExercisePicker.swift) | struct | View | Lets the user choose an exercise from the common exercises grouped by muscle group, from the exercises they named before, or name a new one by searching for it. |
| [`StrengthExercisesFormSections`](../../App/Features/StrengthTraining/StrengthExercisesFormSections.swift) | struct | View | The sections of the workout form to enter the exercises of a strength training workout, one section per exercise with a row per set, followed by a section to add another exercise. |
| [`StrengthSetFormatter`](../../App/Features/StrengthTraining/StrengthExerciseList.swift) | enum | – | Formats the sets of strength training exercises, such as "8 × 80 kg". |
