# Workout map

The full-screen map of a workout's route.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class WorkoutMapRoute["WorkoutMapRoute"] {
        <<struct>>
        id: Workout.ID
        metric: WorkoutChartMetric
    }
    class WorkoutMapRouteUncertaintyOverlay["WorkoutMapRouteUncertaintyOverlay"] {
        <<struct>>
        earthRadiusMeters: Double
        endCapSegmentCount: Int
        coordinates: [CLLocationCoordinate2D]
        fillStyle: AnyShapeStyle
        strokeStyle: AnyShapeStyle
        lineWidth: CGFloat
    }
    class WorkoutMapScene["WorkoutMapScene"] {
        <<struct>>
        environment
        dismiss
        userPreferences: UserPreferences
        sortedRoute: [WorkoutRouteDataSample]
        sectionedRoute: CategorizedArray~Bool, WorkoutRouteDataSample~?
        sectionedHeartRates: CategorizedArray~Bool, any WorkoutHeartRateDataSampleProtocol~?
        sectionedAltitudes: Calculation.SectionedValues~Float~?
        sectionedSpeeds: Calculation.SectionedValues~Float~?
        sectionedPaces: Calculation.SectionedValues~Float~?
        dateRange: ClosedRange~Date~?
        selectedTimestamp: Date?
        selectedChartType: WorkoutChartMetric
        zoomLevel: ChartZoomLevel
        mapStyleSelection: MapStyleSelection
        … 8 more
    }
    class WorkoutMapScene_MapStyleSelection["WorkoutMapScene.MapStyleSelection"] {
        <<enum>>
        id: String
        titleKey: LocalizedStringKey
        systemImage: String
        style: MapStyle
        case standard
        case hybrid
        case imagery
    }
    class WorkoutMapScene_RouteSection["WorkoutMapScene.RouteSection"] {
        <<struct>>
        id: Int
        active: Bool
        coordinates: [CLLocationCoordinate2D]
    }
    class RouteCluster_ID["RouteCluster.ID"] {
        <<Dashboard>>
    }
    class WorkoutChartMetric["WorkoutChartMetric"] {
        <<Shared views>>
    }
    class UserPreferences["UserPreferences"] {
        <<Core: preferences>>
    }
    class WorkoutRouteDataSample["WorkoutRouteDataSample"] {
        <<Core: model>>
    }
    class WorkoutHeartRateDataSampleProtocol["WorkoutHeartRateDataSampleProtocol"] {
        <<Core: model>>
    }
    class ChartZoomLevel["ChartZoomLevel"] {
        <<Shared views>>
    }
    class Spacing["Spacing"] {
        <<Shared views>>
    }
    WorkoutMapRoute --> RouteCluster_ID : id
    WorkoutMapRoute --> WorkoutChartMetric : metric
    WorkoutMapScene --> UserPreferences : userPreferences
    WorkoutMapScene --> WorkoutRouteDataSample : sortedRoute
    WorkoutMapScene --> WorkoutHeartRateDataSampleProtocol : sectionedHeartRates
    WorkoutMapScene --> WorkoutChartMetric : selectedChartType
    WorkoutMapScene --> ChartZoomLevel : zoomLevel
    WorkoutMapScene --> WorkoutMapScene_MapStyleSelection : mapStyleSelection
    WorkoutMapScene --> RouteCluster_ID : id
    WorkoutMapScene --> Spacing : padding
    WorkoutMapScene --> WorkoutMapScene_RouteSection : routeSections
    WorkoutMapScene *-- WorkoutMapScene_MapStyleSelection
    WorkoutMapScene *-- WorkoutMapScene_RouteSection
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`WorkoutMapRoute`](../../App/Features/WorkoutMap/WorkoutMapRoute.swift) | struct | RouteProtocol | – |
| [`WorkoutMapRouteUncertaintyOverlay`](../../App/Features/WorkoutMap/WorkoutMapRouteUncertaintyOverlay.swift) | struct | MapContent | – |
| [`WorkoutMapScene`](../../App/Features/WorkoutMap/WorkoutMapScene.swift) | struct | View | – |
| [`WorkoutMapScene.MapStyleSelection`](../../App/Features/WorkoutMap/WorkoutMapScene.swift) | enum | String, CaseIterable, Identifiable, Hashable | – |
| [`WorkoutMapScene.RouteSection`](../../App/Features/WorkoutMap/WorkoutMapScene.swift) | struct | Identifiable | – |
