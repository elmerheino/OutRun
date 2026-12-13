# Widgets

The widget extension with the workout Live Activity.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class CompleteStrengthSetIntent["CompleteStrengthSetIntent"] {
        <<struct>>
        title: LocalizedStringResource
        isDiscoverable
        handler: ❨@MainActor ❨❩ async → Void❩?
    }
    class WidgetsBundle["WidgetsBundle"] {
        <<struct>>
    }
    class WorkoutAttributes["WorkoutAttributes"] {
        <<struct>>
    }
    class WorkoutAttributes_ContentState["WorkoutAttributes.ContentState"] {
        <<struct>>
        type: WorkoutType
        isPaused: Bool
        duration: DynamicTimeInterval
        distance: Measurement~UnitLength~
        preferences: RawPreferences
        strengthTraining: StrengthTrainingState?
    }
    class WorkoutAttributes_StrengthTrainingState["WorkoutAttributes.StrengthTrainingState"] {
        <<struct>>
        completedSets: Int
        restStartDate: Date?
        nextExerciseName: String?
        nextSetDescription: String?
        hasNextSet: Bool
    }
    class WorkoutLiveActivity["WorkoutLiveActivity"] {
        <<struct>>
        iconHeight: CGFloat
    }
    class WorkoutLiveActivityCompleteSetButton["WorkoutLiveActivityCompleteSetButton"] {
        <<struct>>
        state: WorkoutAttributes.StrengthTrainingState
        isPaused: Bool
    }
    class WorkoutLiveActivityContent["WorkoutLiveActivityContent"] {
        <<struct>>
        family
    }
    class WorkoutLiveActivityDistanceText["WorkoutLiveActivityDistanceText"] {
        <<struct>>
        context: ActivityViewContext~WorkoutAttributes~
    }
    class WorkoutLiveActivityIcon["WorkoutLiveActivityIcon"] {
        <<struct>>
    }
    class WorkoutLiveActivityMediumContent["WorkoutLiveActivityMediumContent"] {
        <<struct>>
        iconHeight: CGFloat
        spacing: CGFloat
        context: ActivityViewContext~WorkoutAttributes~
    }
    class WorkoutLiveActivityNextSetText["WorkoutLiveActivityNextSetText"] {
        <<struct>>
        state: WorkoutAttributes.StrengthTrainingState
    }
    class WorkoutLiveActivityRestTimer["WorkoutLiveActivityRestTimer"] {
        <<struct>>
        state: WorkoutAttributes.StrengthTrainingState
    }
    class WorkoutLiveActivitySmallContent["WorkoutLiveActivitySmallContent"] {
        <<struct>>
        iconHeight: CGFloat
        margin: CGFloat
        context: ActivityViewContext~WorkoutAttributes~
    }
    class WorkoutLiveActivityStrengthContent["WorkoutLiveActivityStrengthContent"] {
        <<struct>>
        state: WorkoutAttributes.StrengthTrainingState
        isPaused: Bool
    }
    class WorkoutLiveActivityStrengthMetrics["WorkoutLiveActivityStrengthMetrics"] {
        <<struct>>
        state: WorkoutAttributes.StrengthTrainingState
    }
    class WorkoutLiveActivityTimer["WorkoutLiveActivityTimer"] {
        <<struct>>
        context: ActivityViewContext~WorkoutAttributes~
    }
    class WorkoutType["WorkoutType"] {
        <<Core: model>>
    }
    class DynamicTimeInterval["DynamicTimeInterval"] {
        <<Core: statistics>>
    }
    WorkoutAttributes_ContentState --> WorkoutType : type
    WorkoutAttributes_ContentState --> DynamicTimeInterval : duration
    WorkoutAttributes_ContentState --> WorkoutAttributes_StrengthTrainingState : strengthTraining
    WorkoutAttributes *-- WorkoutAttributes_ContentState
    WorkoutAttributes *-- WorkoutAttributes_StrengthTrainingState
    WorkoutLiveActivityCompleteSetButton --> WorkoutAttributes_StrengthTrainingState : state
    WorkoutLiveActivityDistanceText --> WorkoutAttributes : context
    WorkoutLiveActivityMediumContent --> WorkoutAttributes : context
    WorkoutLiveActivityNextSetText --> WorkoutAttributes_StrengthTrainingState : state
    WorkoutLiveActivityRestTimer --> WorkoutAttributes_StrengthTrainingState : state
    WorkoutLiveActivitySmallContent --> WorkoutAttributes : context
    WorkoutLiveActivityStrengthContent --> WorkoutAttributes_StrengthTrainingState : state
    WorkoutLiveActivityStrengthMetrics --> WorkoutAttributes_StrengthTrainingState : state
    WorkoutLiveActivityTimer --> WorkoutAttributes : context
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`CompleteStrengthSetIntent`](../../Widgets/WorkoutLiveActivity/CompleteStrengthSetIntent.swift) | struct | LiveActivityIntent | Marks the next set of the strength training workout being recorded as done, from the button in the live activity. |
| [`WidgetsBundle`](../../Widgets/WidgetsBundle.swift) | struct | WidgetBundle | – |
| [`WorkoutAttributes`](../../Widgets/WorkoutLiveActivity/WorkoutAttributes.swift) | struct | ActivityAttributes | – |
| [`WorkoutAttributes.ContentState`](../../Widgets/WorkoutLiveActivity/WorkoutAttributes.swift) | struct | Codable, Hashable, Sendable | – |
| [`WorkoutAttributes.StrengthTrainingState`](../../Widgets/WorkoutLiveActivity/WorkoutAttributes.swift) | struct | Codable, Hashable, Sendable | The progress of a strength training workout, formatted by the app as the widget does not know the exercises. |
| [`WorkoutLiveActivity`](../../Widgets/WorkoutLiveActivity/WorkoutLiveActivity.swift) | struct | Widget | – |
| [`WorkoutLiveActivityCompleteSetButton`](../../Widgets/WorkoutLiveActivity/WorkoutLiveActivityStrengthViews.swift) | struct | View | Marks the next set as done, which restarts the rest timer. |
| [`WorkoutLiveActivityContent`](../../Widgets/WorkoutLiveActivity/WorkoutLiveActivityContent.swift) | struct | View | – |
| [`WorkoutLiveActivityDistanceText`](../../Widgets/WorkoutLiveActivity/WorkoutLiveActivityDistanceText.swift) | struct | View | – |
| [`WorkoutLiveActivityIcon`](../../Widgets/WorkoutLiveActivity/WorkoutLiveActivityIcon.swift) | struct | View | – |
| [`WorkoutLiveActivityMediumContent`](../../Widgets/WorkoutLiveActivity/WorkoutLiveActivityMediumContent.swift) | struct | View | – |
| [`WorkoutLiveActivityNextSetText`](../../Widgets/WorkoutLiveActivity/WorkoutLiveActivityStrengthViews.swift) | struct | View | The next set to do, e.g. |
| [`WorkoutLiveActivityRestTimer`](../../Widgets/WorkoutLiveActivity/WorkoutLiveActivityStrengthViews.swift) | struct | View | The time since the last set was marked as done, counting up; a dash before the first set and while paused. |
| [`WorkoutLiveActivitySmallContent`](../../Widgets/WorkoutLiveActivity/WorkoutLiveActivitySmallContent.swift) | struct | View | – |
| [`WorkoutLiveActivityStrengthContent`](../../Widgets/WorkoutLiveActivity/WorkoutLiveActivityStrengthViews.swift) | struct | View | The strength training part of the live activity: rest, sets and the button on top, the next set below. |
| [`WorkoutLiveActivityStrengthMetrics`](../../Widgets/WorkoutLiveActivity/WorkoutLiveActivityStrengthViews.swift) | struct | View | The rest timer with its label and the number of sets done, shown instead of the distance during strength training. |
| [`WorkoutLiveActivityTimer`](../../Widgets/WorkoutLiveActivity/WorkoutLiveActivityTimer.swift) | struct | View | – |
