# Calendar

The calendar of workouts and the list of workouts on a day.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class CalendarDayCell["CalendarDayCell"] {
        <<struct>>
        day: Int
        entries: [CalendarDayEntry]
        isToday: Bool
        action: ❨❩ → Void
        hasWorkouts: Bool
    }
    class CalendarDayEntry["CalendarDayEntry"] {
        <<struct>>
        id: Workout.ID
        type: WorkoutType
    }
    class CalendarLegend["CalendarLegend"] {
        <<struct>>
    }
    class CalendarMonth["CalendarMonth"] {
        <<struct>>
        id: Date
        range: Range~Date~
    }
    class CalendarMonthView["CalendarMonthView"] {
        <<struct>>
        modelContext
        locale
        month: CalendarMonth
        action: Action
        gridColumns: [GridItem]
        monthTitle: String
    }
    class CalendarMonthView_GridCell["CalendarMonthView.GridCell"] {
        <<enum>>
        case placeholder
        case day❨number: Int, entries: [CalendarDayEntry], isToday: Bool❩
    }
    class CalendarRoute["CalendarRoute"] {
        <<struct>>
    }
    class CalendarRoutingScope["CalendarRoutingScope"] {
        <<struct>>
    }
    class CalendarScene["CalendarScene"] {
        <<struct>>
        dismiss
        node: RouterNode
        toolbarBackgroundVisibility: Visibility
        months: [CalendarMonth]
        gridColumns: [GridItem]
        weekdayLabels: [String]
    }
    class WorkoutSelectionRoute["WorkoutSelectionRoute"] {
        <<struct>>
        startDate: Date
        endDate: Date
    }
    class WorkoutSelectionScene["WorkoutSelectionScene"] {
        <<struct>>
        node: RouterNode
    }
    class RouteCluster_ID["RouteCluster.ID"] {
        <<Dashboard>>
    }
    class WorkoutType["WorkoutType"] {
        <<Core: model>>
    }
    class WorkoutSyncOption_Action["WorkoutSyncOption.Action"] {
        <<Core: sync>>
    }
    CalendarDayCell --> CalendarDayEntry : entries
    CalendarDayEntry --> RouteCluster_ID : id
    CalendarDayEntry --> WorkoutType : type
    CalendarMonthView --> CalendarMonth : month
    CalendarMonthView --> WorkoutSyncOption_Action : action
    CalendarMonthView *-- CalendarMonthView_GridCell
    CalendarScene --> CalendarMonth : months
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`CalendarDayCell`](../../App/Features/Calendar/CalendarDayCell.swift) | struct | View | – |
| [`CalendarDayEntry`](../../App/Features/Calendar/CalendarDayEntry.swift) | struct | – | – |
| [`CalendarLegend`](../../App/Features/Calendar/CalendarLegend.swift) | struct | View | – |
| [`CalendarMonth`](../../App/Features/Calendar/CalendarMonth.swift) | struct | Identifiable, Comparable | – |
| [`CalendarMonthView`](../../App/Features/Calendar/CalendarMonthView.swift) | struct | View | – |
| [`CalendarMonthView.GridCell`](../../App/Features/Calendar/CalendarMonthView.swift) | enum | – | – |
| [`CalendarRoute`](../../App/Features/Calendar/CalendarRoute.swift) | struct | RouteProtocol | – |
| [`CalendarRoutingScope`](../../App/Features/Calendar/CalendarRoutingScope.swift) | struct | RoutingScope | – |
| [`CalendarScene`](../../App/Features/Calendar/CalendarScene.swift) | struct | View | – |
| [`WorkoutSelectionRoute`](../../App/Features/Calendar/WorkoutSelectionRoute.swift) | struct | RouteProtocol | – |
| [`WorkoutSelectionScene`](../../App/Features/Calendar/WorkoutSelectionScene.swift) | struct | View | – |
