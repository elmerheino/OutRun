# Widgets

The widget extension with the workout Live Activity.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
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
    }
    class WorkoutLiveActivity["WorkoutLiveActivity"] {
        <<struct>>
        iconHeight: CGFloat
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
    class WorkoutLiveActivitySmallContent["WorkoutLiveActivitySmallContent"] {
        <<struct>>
        iconHeight: CGFloat
        margin: CGFloat
        context: ActivityViewContext~WorkoutAttributes~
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
    WorkoutAttributes *-- WorkoutAttributes_ContentState
    WorkoutLiveActivityDistanceText --> WorkoutAttributes : context
    WorkoutLiveActivityMediumContent --> WorkoutAttributes : context
    WorkoutLiveActivitySmallContent --> WorkoutAttributes : context
    WorkoutLiveActivityTimer --> WorkoutAttributes : context
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`WidgetsBundle`](../../Widgets/WidgetsBundle.swift) | struct | WidgetBundle | – |
| [`WorkoutAttributes`](../../Widgets/WorkoutLiveActivity/WorkoutAttributes.swift) | struct | ActivityAttributes | – |
| [`WorkoutAttributes.ContentState`](../../Widgets/WorkoutLiveActivity/WorkoutAttributes.swift) | struct | Codable, Hashable, Sendable | – |
| [`WorkoutLiveActivity`](../../Widgets/WorkoutLiveActivity/WorkoutLiveActivity.swift) | struct | Widget | – |
| [`WorkoutLiveActivityContent`](../../Widgets/WorkoutLiveActivity/WorkoutLiveActivityContent.swift) | struct | View | – |
| [`WorkoutLiveActivityDistanceText`](../../Widgets/WorkoutLiveActivity/WorkoutLiveActivityDistanceText.swift) | struct | View | – |
| [`WorkoutLiveActivityIcon`](../../Widgets/WorkoutLiveActivity/WorkoutLiveActivityIcon.swift) | struct | View | – |
| [`WorkoutLiveActivityMediumContent`](../../Widgets/WorkoutLiveActivity/WorkoutLiveActivityMediumContent.swift) | struct | View | – |
| [`WorkoutLiveActivitySmallContent`](../../Widgets/WorkoutLiveActivity/WorkoutLiveActivitySmallContent.swift) | struct | View | – |
| [`WorkoutLiveActivityTimer`](../../Widgets/WorkoutLiveActivity/WorkoutLiveActivityTimer.swift) | struct | View | – |
