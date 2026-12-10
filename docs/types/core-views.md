# Core: views

Views shared by the app and the widgets.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class AnyWorkoutCardStyle["AnyWorkoutCardStyle"] {
        <<struct>>
        makeBody: ❨Configuration❩ → AnyView
    }
    class DayTimelineSchedule["DayTimelineSchedule"] {
        <<struct>>
    }
    class DefaultWorkoutCardStyle["DefaultWorkoutCardStyle"] {
        <<struct>>
    }
    class HeartRateText["HeartRateText"] {
        <<struct>>
        locale
        text: String
    }
    class RelativeDayDateText["RelativeDayDateText"] {
        <<struct>>
        date: Date
    }
    class ResolveTintColorUIView["ResolveTintColorUIView"] {
        <<class>>
        oldHexValue: String?
        onResolve: ❨CGColor❩ → Void
        isRenderingForSnapshot: Bool
    }
    class ResolveTintColorView["ResolveTintColorView"] {
        <<struct>>
        onResolve: ❨CGColor❩ → Void
    }
    class StaticWorkoutMap["StaticWorkoutMap"] {
        <<struct>>
        environment
        modelContext
        image: UIImage?
        size: CGSize
        task: Task~Void, Never~?
        error: Error?
        animate: Bool
        showError: Bool
        resolvedTintColor: CGColor?
        colorScheme: ColorScheme?
        identifier: UUID
        providedTintColor: CGColor?
        insets: EdgeInsets
        tintColor: CGColor?
    }
    class WorkoutCard["WorkoutCard"] {
        <<struct>>
        style
    }
    class WorkoutCardStyle["WorkoutCardStyle"] {
        <<protocol>>
    }
    class WorkoutCardStyleConfiguration["WorkoutCardStyleConfiguration"] {
        <<struct>>
        workout: any WorkoutProtocol
    }
    class WorkoutCardStyleKey["WorkoutCardStyleKey"] {
        <<struct>>
        defaultValue: any WorkoutCardStyle
    }
    class WorkoutHeaderLabeledContent["WorkoutHeaderLabeledContent"] {
        <<struct>>
        name: String?
        type: WorkoutType
        date: Date
    }
    class WorkoutMetricLabeledContent["WorkoutMetricLabeledContent"] {
        <<struct>>
        label: ❨❩ → Label
        metricValue: WorkoutMetric.ValueRepresentation
    }
    class WorkoutMetricText["WorkoutMetricText"] {
        <<struct>>
        locale
        metricValue: WorkoutMetric.ValueRepresentation?
        longDistanceUnit: UnitLength
        generalDistanceUnit: UnitLength
        energyUnit: UnitEnergy
        speedUnit: UnitSpeed
        liftingWeightUnit: UnitMass
    }
    class WorkoutRouteMap["WorkoutRouteMap"] {
        <<struct>>
        environment
        showUserLocation: Bool
    }
    class WorkoutProtocol["WorkoutProtocol"] {
        <<Core: model>>
    }
    class WorkoutType["WorkoutType"] {
        <<Core: model>>
    }
    class WorkoutMetric_ValueRepresentation["WorkoutMetric.ValueRepresentation"] {
        <<Core: statistics>>
    }
    AnyWorkoutCardStyle ..|> WorkoutCardStyle
    DefaultWorkoutCardStyle ..|> WorkoutCardStyle
    WorkoutCardStyleConfiguration --> WorkoutProtocol : workout
    WorkoutCardStyleKey --> WorkoutCardStyle : defaultValue
    WorkoutHeaderLabeledContent --> WorkoutType : type
    WorkoutMetricLabeledContent --> WorkoutMetric_ValueRepresentation : metricValue
    WorkoutMetricText --> WorkoutMetric_ValueRepresentation : metricValue
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`AnyWorkoutCardStyle`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Views/WorkoutCard.swift) | struct | WorkoutCardStyle | – |
| [`DayTimelineSchedule`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Views/RelativeDayDateText.swift) | struct | TimelineSchedule | – |
| [`DefaultWorkoutCardStyle`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Views/WorkoutCard.swift) | struct | WorkoutCardStyle | – |
| [`HeartRateText`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Views/HeartRateText.swift) | struct | View | – |
| [`RelativeDayDateText`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Views/RelativeDayDateText.swift) | struct | View | – |
| [`ResolveTintColorUIView`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Views/ResolveTintColorView.swift) | class | UIView | – |
| [`ResolveTintColorView`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Views/ResolveTintColorView.swift) | struct | UIViewRepresentable | – |
| [`StaticWorkoutMap`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Views/StaticWorkoutMap.swift) | struct | View | – |
| [`WorkoutCard`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Views/WorkoutCard.swift) | struct | View | – |
| [`WorkoutCardStyle`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Views/WorkoutCard.swift) | protocol | Sendable | – |
| [`WorkoutCardStyleConfiguration`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Views/WorkoutCard.swift) | struct | – | – |
| [`WorkoutCardStyleKey`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Views/WorkoutCard.swift) | struct | EnvironmentKey | – |
| [`WorkoutHeaderLabeledContent`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Views/WorkoutHeaderLabeledContent.swift) | struct | View | – |
| [`WorkoutMetricLabeledContent`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Views/WorkoutMetricLabeledContent.swift) | struct | View | A container for attaching a label to a WorkoutMetricText view. |
| [`WorkoutMetricText`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Views/WorkoutMetricText.swift) | struct | View | – |
| [`WorkoutRouteMap`](../../JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Views/WorkoutRouteMap.swift) | struct | View | – |
