# Dashboard

The dashboard with its widgets, the distance calendar and the routes map.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class DashboardScene["DashboardScene"] {
        <<struct>>
        calendar
    }
    class DistanceCalendarRoute["DistanceCalendarRoute"] {
        <<struct>>
    }
    class DistanceCalendarScene["DistanceCalendarScene"] {
        <<struct>>
        calendar
        workouts: [Workout]
        granularity: DistancePeriodGranularity
        periods: [DistancePeriod]
        selectedPeriodID: DistancePeriod.ID?
        entriesByDay: [Date: [DistanceEntry]]
        selectedIndex: Int?
        anchorDate: Date
    }
    class DistanceEntry["DistanceEntry"] {
        <<struct>>
        id: Workout.ID
        type: WorkoutType
        distance: Double
        startDate: Date
        calendarDayEntry: CalendarDayEntry
    }
    class DistancePeriod["DistancePeriod"] {
        <<struct>>
        interval: DateInterval
        id: Date
    }
    class DistancePeriodGranularity["DistancePeriodGranularity"] {
        <<enum>>
        id: Self
        component: Calendar.Component
        titleKey: LocalizedStringKey
        case day
        case week
        case month
        case year
    }
    class DistancePeriodPage["DistancePeriodPage"] {
        <<struct>>
        calendar
        granularity: DistancePeriodGranularity
        entriesByDay: [Date: [DistanceEntry]]
        selectDay: ❨Date❩ → Void
        selectMonth: ❨Date❩ → Void
        entries: [DistanceEntry]
        months: [DateInterval]
        title: String
    }
    class RouteCluster["RouteCluster"] {
        <<struct>>
        id: ID
        count: Int
        center: MKMapPoint
        rect: MKMapRect
        type: WorkoutType
        coordinate: CLLocationCoordinate2D
    }
    class RouteCluster_ID["RouteCluster.ID"] {
        <<struct>>
        x: Int
        y: Int
    }
    class RouteClusterBubble["RouteClusterBubble"] {
        <<struct>>
        count: Int
        color: Color
    }
    class RoutePoint["RoutePoint"] {
        <<struct>>
        latitude: Double
        longitude: Double
        coordinate: CLLocationCoordinate2D
        mapPoint: MKMapPoint
    }
    class RoutesMapContent["RoutesMapContent"] {
        <<struct>>
        overviews: [WorkoutRouteOverview]
        selectedID: WorkoutRouteOverview.ID?
        lineWidth: CGFloat
    }
    class RoutesMapLayout["RoutesMapLayout"] {
        <<struct>>
        minimumRouteSize: Double
        clusterSpacing: Double
        routes: [WorkoutRouteOverview]
        clusters: [RouteCluster]
    }
    class RoutesMapRoute["RoutesMapRoute"] {
        <<struct>>
    }
    class RoutesMapScene["RoutesMapScene"] {
        <<struct>>
        tapTolerance: CGFloat
        minimumCameraDistance: Double
        summaryMaximumVisibleWidth: CLLocationDistance
        modelContext
        workouts: [Workout]
        position: MapCameraPosition
        didPositionCamera
        selectedWorkout: Workout?
        mapWidth: CGFloat
        mapPointsPerPoint: Double?
        visibleArea: ❨rect: MKMapRect, width: CLLocationDistance❩?
        isSummaryExpanded
        scrubbedID: WorkoutRouteOverview.ID?
        store
        … 2 more
    }
    class RoutesMapSummaryCard["RoutesMapSummaryCard"] {
        <<struct>>
        workouts: [WorkoutRouteOverview]
        isExpanded: Bool
        scrubbedID: WorkoutRouteOverview.ID?
        select: @MainActor ❨WorkoutRouteOverview.ID❩ → Void
        scrubAreaWidth: CGFloat
        totals: [SportDistance]
    }
    class RoutesMapWidget["RoutesMapWidget"] {
        <<struct>>
        modelContext
        store
        action: ❨❩ → Void
    }
    class SportDistance["SportDistance"] {
        <<struct>>
        type: WorkoutType
        distance: Double
        workoutCount: Int
        id: String
    }
    class SportDistanceList["SportDistanceList"] {
        <<struct>>
        totals: [SportDistance]
    }
    class TrainingLoadChart["TrainingLoadChart"] {
        <<struct>>
        fitnessColor: Color
        fatigueColor: Color
        stressColor: Color
        calendar
        metric: TrainingLoadMetric
        isCompact: Bool
        selection: Binding~Date?~?
        dateDomain: ClosedRange~Date~
        selectedDay: TrainingLoadDay?
        zoneBoundaries: [Double]
        valueDomain: ClosedRange~Double~
        weeklyStress: [WeeklyStress]
        dateFormat: Date.FormatStyle
    }
    class TrainingLoadChart_WeeklyStress["TrainingLoadChart.WeeklyStress"] {
        <<struct>>
        week: Date
        stressScore: Double
        id: Date
    }
    class TrainingLoadMetric["TrainingLoadMetric"] {
        <<enum>>
        id: Self
        titleKey: LocalizedStringKey
        descriptionKey: LocalizedStringKey
        zones: [TrainingLoadZone]
        case trend
        case form
        case fitness
        case stress
    }
    class TrainingLoadPeriod["TrainingLoadPeriod"] {
        <<enum>>
        id: Self
        titleKey: LocalizedStringKey
        case sixWeeks
        case threeMonths
        case sixMonths
        case year
        case all
    }
    class TrainingLoadRoute["TrainingLoadRoute"] {
        <<struct>>
    }
    class TrainingLoadScene["TrainingLoadScene"] {
        <<struct>>
        calendar
        entries: [TrainingStressEntry]
        days: [TrainingLoadDay]
        metric: TrainingLoadMetric
        period: TrainingLoadPeriod
        sport: WorkoutType?
        selectedDate: Date?
        sports: [WorkoutType]
        filteredEntries: [TrainingStressEntry]
        periodStartDate: Date?
        periodDays: [TrainingLoadDay]
        selectedDay: TrainingLoadDay?
    }
    class TrainingLoadValue["TrainingLoadValue"] {
        <<struct>>
        titleKey: LocalizedStringKey
        value: Double
        showsSign: Bool
        fractionDigits: Int
        color: Color?
    }
    class TrainingLoadWidget["TrainingLoadWidget"] {
        <<struct>>
        shownDays
        calendar
        days: [TrainingLoadDay]
        action: ❨❩ → Void
        recentDays: [TrainingLoadDay]
    }
    class TrainingLoadZone["TrainingLoadZone"] {
        <<struct>>
        id: Int
        titleKey: LocalizedStringKey
        descriptionKey: LocalizedStringKey
        color: Color
        lowerBound: Double?
        upperBound: Double?
    }
    class TrainingStressEntry["TrainingStressEntry"] {
        <<struct>>
        id: Workout.ID
        type: WorkoutType
        startDate: Date
        stressScore: Double
    }
    class WeekdayHeader["WeekdayHeader"] {
        <<struct>>
        calendar
        weekdayLabels: [String]
    }
    class WorkoutRouteCallout["WorkoutRouteCallout"] {
        <<struct>>
        workout: WorkoutRouteOverview
    }
    class WorkoutRouteOverview["WorkoutRouteOverview"] {
        <<struct>>
        id: Workout.ID
        type: WorkoutType
        startDate: Date
        distance: Double
        activeDuration: TimeInterval
        points: [RoutePoint]
        bounds: ❨minX: Double, minY: Double, maxX: Double, maxY: Double❩
        topPoint: RoutePoint
        coordinates: [CLLocationCoordinate2D]
        boundingRect: MKMapRect
    }
    class WorkoutRouteOverviewStore["WorkoutRouteOverviewStore"] {
        <<class>>
        shared
        minimumPointDistance: CLLocationDistance
        homeRadius: CLLocationDistance
        overviews: [WorkoutRouteOverview]
        homeRect: MKMapRect?
        isLoading
        loadedSignature: Int?
        loadTask: Task~Void, Never~?
    }
    class WorkoutRouteRow["WorkoutRouteRow"] {
        <<struct>>
        workout: WorkoutRouteOverview
    }
    class YearDistanceWidget["YearDistanceWidget"] {
        <<struct>>
        locale
        userPreferences: UserPreferences
        year: DateInterval
        action: ❨❩ → Void
        entries: [DistanceEntry]
        totalDistance: Double
        yearTitle: String
    }
    class YearDistanceWidget_MonthlyDistance["YearDistanceWidget.MonthlyDistance"] {
        <<struct>>
        month: Date
        type: WorkoutType
        distance: Double
        id: String
    }
    class YearDistanceWidget_MonthlyDistance_Key["YearDistanceWidget.MonthlyDistance.Key"] {
        <<struct>>
        month: Date
        type: WorkoutType
    }
    class ZoneDistributionBar["ZoneDistributionBar"] {
        <<struct>>
        zones: [TrainingLoadZone]
        values: [Double]
    }
    class Workout["Workout"] {
        <<Core: model>>
    }
    class WorkoutType["WorkoutType"] {
        <<Core: model>>
    }
    class CalendarDayEntry["CalendarDayEntry"] {
        <<Calendar>>
    }
    class TrainingLoadDay["TrainingLoadDay"] {
        <<Core: statistics>>
    }
    class UserPreferences["UserPreferences"] {
        <<Core: preferences>>
    }
    DistanceCalendarScene --> Workout : workouts
    DistanceCalendarScene --> DistancePeriodGranularity : granularity
    DistanceCalendarScene --> DistancePeriod : periods
    DistanceCalendarScene --> RouteCluster_ID : selectedPeriodID
    DistanceCalendarScene --> DistanceEntry : entriesByDay
    DistanceEntry --> RouteCluster_ID : id
    DistanceEntry --> WorkoutType : type
    DistanceEntry --> CalendarDayEntry : calendarDayEntry
    DistancePeriodPage --> DistancePeriodGranularity : granularity
    DistancePeriodPage --> DistanceEntry : entriesByDay
    RouteCluster --> RouteCluster_ID : id
    RouteCluster --> WorkoutType : type
    RouteCluster *-- RouteCluster_ID
    RoutesMapContent --> WorkoutRouteOverview : overviews
    RoutesMapContent --> RouteCluster_ID : selectedID
    RoutesMapLayout --> WorkoutRouteOverview : routes
    RoutesMapLayout --> RouteCluster : clusters
    RoutesMapScene --> Workout : workouts
    RoutesMapScene --> RouteCluster_ID : scrubbedID
    RoutesMapScene --> RoutesMapLayout : layout
    RoutesMapSummaryCard --> WorkoutRouteOverview : workouts
    RoutesMapSummaryCard --> RouteCluster_ID : scrubbedID
    RoutesMapSummaryCard --> SportDistance : totals
    SportDistance --> WorkoutType : type
    SportDistanceList --> SportDistance : totals
    TrainingLoadChart --> TrainingLoadMetric : metric
    TrainingLoadChart --> TrainingLoadDay : selectedDay
    TrainingLoadChart --> TrainingLoadChart_WeeklyStress : weeklyStress
    TrainingLoadChart *-- TrainingLoadChart_WeeklyStress
    TrainingLoadMetric --> TrainingLoadZone : zones
    TrainingLoadScene --> TrainingStressEntry : entries
    TrainingLoadScene --> TrainingLoadDay : days
    TrainingLoadScene --> TrainingLoadMetric : metric
    TrainingLoadScene --> TrainingLoadPeriod : period
    TrainingLoadScene --> WorkoutType : sport
    TrainingLoadWidget --> TrainingLoadDay : days
    TrainingStressEntry --> RouteCluster_ID : id
    TrainingStressEntry --> WorkoutType : type
    WorkoutRouteCallout --> WorkoutRouteOverview : workout
    WorkoutRouteOverview --> RouteCluster_ID : id
    WorkoutRouteOverview --> WorkoutType : type
    WorkoutRouteOverview --> RoutePoint : points
    WorkoutRouteOverviewStore --> WorkoutRouteOverview : overviews
    WorkoutRouteRow --> WorkoutRouteOverview : workout
    YearDistanceWidget --> UserPreferences : userPreferences
    YearDistanceWidget --> DistanceEntry : entries
    YearDistanceWidget_MonthlyDistance --> WorkoutType : type
    YearDistanceWidget *-- YearDistanceWidget_MonthlyDistance
    YearDistanceWidget_MonthlyDistance_Key --> WorkoutType : type
    YearDistanceWidget_MonthlyDistance *-- YearDistanceWidget_MonthlyDistance_Key
    ZoneDistributionBar --> TrainingLoadZone : zones
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`DashboardScene`](../../App/Features/Dashboard/DashboardScene.swift) | struct | View | A tab with widgets summarising the workouts. |
| [`DistanceCalendarRoute`](../../App/Features/Dashboard/DashboardScene.swift) | struct | RouteProtocol | – |
| [`DistanceCalendarScene`](../../App/Features/Dashboard/DistanceCalendarScene.swift) | struct | View | Shows the workouts and the distance covered per day, week, month or year in a calendar that can be swiped through. |
| [`DistanceEntry`](../../App/Features/Dashboard/DistancePeriod.swift) | struct | Identifiable | The information about a workout needed by the dashboard. |
| [`DistancePeriod`](../../App/Features/Dashboard/DistancePeriod.swift) | struct | Hashable, Identifiable | A period of time shown on one page of the distance calendar. |
| [`DistancePeriodGranularity`](../../App/Features/Dashboard/DistancePeriod.swift) | enum | CaseIterable, Hashable, Identifiable | The length of the periods the distance calendar shows. |
| [`DistancePeriodPage`](../../App/Features/Dashboard/DistancePeriodPage.swift) | struct | View | One page of the distance calendar: a calendar of the period with the workouts marked, followed by the distance covered per sport. |
| [`RouteCluster`](../../App/Features/Dashboard/RoutesMap/RoutesMapLayout.swift) | struct | Identifiable, Sendable | Workouts whose routes are too small to be seen at the current zoom level, grouped by where they took place. |
| [`RouteCluster.ID`](../../App/Features/Dashboard/RoutesMap/RoutesMapLayout.swift) | struct | Hashable, Sendable | – |
| [`RouteClusterBubble`](../../App/Features/Dashboard/RoutesMap/RouteClusterBubble.swift) | struct | View | A bubble with the number of workouts in a place, shown on the routes map when their routes are too small to see. |
| [`RoutePoint`](../../App/Features/Dashboard/RoutesMap/WorkoutRouteOverview.swift) | struct | Hashable, Sendable | A point of a route, kept as plain values so routes can be prepared in the background. |
| [`RoutesMapContent`](../../App/Features/Dashboard/RoutesMap/RoutesMapContent.swift) | struct | MapContent | The routes of many workouts drawn on a map in the colours of their sports, with an optionally highlighted route on top. |
| [`RoutesMapLayout`](../../App/Features/Dashboard/RoutesMap/RoutesMapLayout.swift) | struct | Sendable | Decides which routes are drawn as lines and which are combined into RouteCluster bubbles for the current zoom level. |
| [`RoutesMapRoute`](../../App/Features/Dashboard/RoutesMap/RoutesMapScene.swift) | struct | RouteProtocol | – |
| [`RoutesMapScene`](../../App/Features/Dashboard/RoutesMap/RoutesMapScene.swift) | struct | View | Shows the routes of all workouts on one map. |
| [`RoutesMapSummaryCard`](../../App/Features/Dashboard/RoutesMap/RoutesMapSummaryCard.swift) | struct | View | Summarises the workouts visible on the routes map with their distance per sport. |
| [`RoutesMapWidget`](../../App/Features/Dashboard/RoutesMap/RoutesMapWidget.swift) | struct | View | Shows a preview of the routes of all workouts on a map. |
| [`SportDistance`](../../App/Features/Dashboard/DistancePeriod.swift) | struct | Identifiable | The distance of a sport within a period. |
| [`SportDistanceList`](../../App/Features/Dashboard/SportDistanceList.swift) | struct | View | Lists the distance per sport, each with the colour used for the sport in the calendar. |
| [`TrainingLoadChart`](../../App/Features/Dashboard/TrainingLoad/TrainingLoadChart.swift) | struct | View | Shows a metric of the training load over time, with its zones highlighted in the background. |
| [`TrainingLoadChart.WeeklyStress`](../../App/Features/Dashboard/TrainingLoad/TrainingLoadChart.swift) | struct | Identifiable | – |
| [`TrainingLoadMetric`](../../App/Features/Dashboard/TrainingLoad/TrainingLoadMetric.swift) | enum | CaseIterable, Hashable, Identifiable | The value of the training load a chart shows. |
| [`TrainingLoadPeriod`](../../App/Features/Dashboard/TrainingLoad/TrainingLoadMetric.swift) | enum | CaseIterable, Hashable, Identifiable | The span of time the training load scene shows. |
| [`TrainingLoadRoute`](../../App/Features/Dashboard/TrainingLoad/TrainingLoadScene.swift) | struct | RouteProtocol | – |
| [`TrainingLoadScene`](../../App/Features/Dashboard/TrainingLoad/TrainingLoadScene.swift) | struct | View | Analyses the development of fitness, fatigue and form over a selectable period, following the performance management chart. |
| [`TrainingLoadValue`](../../App/Features/Dashboard/TrainingLoad/TrainingLoadWidget.swift) | struct | View | A value of the training load with its title. |
| [`TrainingLoadWidget`](../../App/Features/Dashboard/TrainingLoad/TrainingLoadWidget.swift) | struct | View | Shows whether fitness is being gained, kept or lost, with the weekly ramp rate of the fitness over the last six weeks. |
| [`TrainingLoadZone`](../../App/Features/Dashboard/TrainingLoad/TrainingLoadMetric.swift) | struct | Identifiable | A range of values of a metric drawn as a coloured band behind a chart. |
| [`TrainingStressEntry`](../../App/Features/Dashboard/TrainingLoad/TrainingLoadMetric.swift) | struct | Identifiable | The information about a workout needed for the training load. |
| [`WeekdayHeader`](../../App/Features/Dashboard/SportDistanceList.swift) | struct | View | The weekday symbols in the order of the calendar's first weekday, as the header of a calendar grid. |
| [`WorkoutRouteCallout`](../../App/Features/Dashboard/RoutesMap/RoutesMapSummaryCard.swift) | struct | View | A small bubble with the core details of a workout, shown above its route while browsing the workouts in view. |
| [`WorkoutRouteOverview`](../../App/Features/Dashboard/RoutesMap/WorkoutRouteOverview.swift) | struct | Identifiable, Sendable | The route of a workout reduced to what is needed to show many routes on one map. |
| [`WorkoutRouteOverviewStore`](../../App/Features/Dashboard/RoutesMap/WorkoutRouteOverview.swift) | class | – | Loads the routes of all workouts in the background and keeps them, so the routes widget and map share them and only reload once workouts change. |
| [`WorkoutRouteRow`](../../App/Features/Dashboard/RoutesMap/RoutesMapSummaryCard.swift) | struct | View | A row with the core details of a workout in the list of workouts in view. |
| [`YearDistanceWidget`](../../App/Features/Dashboard/YearDistanceWidget.swift) | struct | View | Shows the distance covered within a year, by month and by sport. |
| [`YearDistanceWidget.MonthlyDistance`](../../App/Features/Dashboard/YearDistanceWidget.swift) | struct | Identifiable | – |
| [`YearDistanceWidget.MonthlyDistance.Key`](../../App/Features/Dashboard/YearDistanceWidget.swift) | struct | Hashable | – |
| [`ZoneDistributionBar`](../../App/Features/Dashboard/TrainingLoad/TrainingLoadScene.swift) | struct | View | Shows the share of values in each zone as a horizontal bar. |
