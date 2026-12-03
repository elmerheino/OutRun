# Shared views

Views, charts, modifiers and styles used across the app.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class ActionButton["ActionButton"] {
        <<struct>>
        prominent: Bool
        maxWidth: CGFloat?
        action: ❨❩ → Void
        label: ❨❩ → Label
    }
    class ActionButtonStyle["ActionButtonStyle"] {
        <<struct>>
    }
    class ActionProminentButtonStyle["ActionProminentButtonStyle"] {
        <<struct>>
    }
    class AttentionBadge["AttentionBadge"] {
        <<struct>>
    }
    class AxisGeometryReader["AxisGeometryReader"] {
        <<struct>>
        size: CGFloat
        axis: Axis
        alignment: Alignment
        content: ❨_ size: CGFloat❩ → Content
    }
    class AxisGeometryReader_SizeKey["AxisGeometryReader.SizeKey"] {
        <<struct>>
        defaultValue: CGFloat
    }
    class BackgroundBlackoutGradient["BackgroundBlackoutGradient"] {
        <<struct>>
        startPoint: UnitPoint
        endPoint: UnitPoint
        foregroundStyle: ForegroundStyle
        maskColors: [Color]
    }
    class ChartInteractionGesture["ChartInteractionGesture"] {
        <<struct>>
        kind: Kind
        action: ❨Phase, CGPoint❩ → Void
    }
    class ChartInteractionGesture_Coordinator["ChartInteractionGesture.Coordinator"] {
        <<class>>
    }
    class ChartInteractionGesture_Kind["ChartInteractionGesture.Kind"] {
        <<enum>>
        case tap
        case hold❨minimumDuration: TimeInterval
        case horizontalDrag
    }
    class ChartInteractionGesture_Phase["ChartInteractionGesture.Phase"] {
        <<enum>>
        case changed
        case ended
    }
    class ChartMemo["ChartMemo"] {
        <<class>>
        entry: ❨key: Key, value: Value❩?
    }
    class ChartSectionsKey["ChartSectionsKey"] {
        <<struct>>
        sections: [Section]
    }
    class ChartSectionsKey_Section["ChartSectionsKey.Section"] {
        <<struct>>
        category: Bool
        count: Int
        first: Date?
        last: Date?
    }
    class ChartSelectionBubble["ChartSelectionBubble"] {
        <<struct>>
        time: String
        value: String
    }
    class ChartSelectionOverlay["ChartSelectionOverlay"] {
        <<struct>>
        proxy: ChartProxy
        selectedDate: Date?
        handlesGestures: Bool
        selection: Date?
        dateRange: ClosedRange~Date~
        onTap: ❨❨❩ → Void❩?
        bubble: ❨❩ → Bubble
    }
    class ChartSelectionOverlay_BubbleLayout["ChartSelectionOverlay.BubbleLayout"] {
        <<struct>>
        anchorX: CGFloat
    }
    class ChartTimeAxis["ChartTimeAxis"] {
        <<enum>>
        strides: [TimeInterval]
    }
    class ChartWindow["ChartWindow"] {
        <<struct>>
        range: ClosedRange~Date~
    }
    class ChartZoomLevel["ChartZoomLevel"] {
        <<enum>>
        id: Self
        case whole
        case span❨TimeInterval❩
    }
    class ChartZoomPicker["ChartZoomPicker"] {
        <<struct>>
        selection: ChartZoomLevel
        duration: TimeInterval
        levels: [ChartZoomLevel]
    }
    class CloseToolbarItemViewModifier["CloseToolbarItemViewModifier"] {
        <<struct>>
        dismiss
    }
    class CompatibleRegularGlassEffectViewModifier["CompatibleRegularGlassEffectViewModifier"] {
        <<struct>>
        clipShape: ClipShape
    }
    class CornerRadius["CornerRadius"] {
        <<enum>>
        rawValue: CGFloat
        case extraSmall
        case small
        case regular
        case large
        case extraLarge
    }
    class CustomBottomSafeAreaBarViewModifier["CustomBottomSafeAreaBarViewModifier"] {
        <<struct>>
        ignoredSafeAreaRegions: SafeAreaRegions
        blackoutBackground: Bool
        safeAreaBarContent: ❨❩ → SafeAreaBarContent
    }
    class DateOffsetPicker["DateOffsetPicker"] {
        <<struct>>
        showPopover
        date: Date
        startDate: Date
        endDate: Date
        canSelectEndDate: Bool
        maxOffset: TimeInterval
        offset: TimeInterval
        maxSelectionOffset: TimeInterval
        hours: Int
        minutes: Int
        seconds: Int
        maxHours: Int
        maxMinutes: Int
        maxSeconds: Int
        … 1 more
    }
    class DynamicSheetViewModifier["DynamicSheetViewModifier"] {
        <<struct>>
        isPresented: Bool
        sheetContentHeight: CGFloat?
        onDismiss: ❨❨❩ → Void❩?
        sheetContent: ❨❩ → SheetContent
        presentationDetents: Set~PresentationDetent~
    }
    class ErrorNotice["ErrorNotice"] {
        <<struct>>
        error: Error
        iconSize: CGFloat
    }
    class EstimatedTimeRemainingText["EstimatedTimeRemainingText"] {
        <<struct>>
        estimatedEnd: Date?
    }
    class GreetingText["GreetingText"] {
        <<struct>>
        name: String
    }
    class GreetingText_Schedule["GreetingText.Schedule"] {
        <<struct>>
    }
    class HeartRateChart["HeartRateChart"] {
        <<struct>>
        internalSelectedDate: Date?
        scrollPosition: Date
        windowStep
        preparedMemo
        renderedItemsMemo
        sectionedSamples: CategorizedArray~Bool, any WorkoutHeartRateDataSampleProtocol~
        dateRange: ClosedRange~Date~
        zoomLevel: ChartZoomLevel
        selection: Binding~Date?~?
        onTap: ❨❨❩ → Void❩?
        duration: TimeInterval
        visibleLength: TimeInterval
        isScrollable: Bool
        preparedKey: PreparedKey
        … 7 more
    }
    class HeartRateChart_ClipShape["HeartRateChart.ClipShape"] {
        <<struct>>
        start: UInt8
        end: UInt8
        min: UInt8
        max: UInt8
    }
    class HeartRateChart_Item["HeartRateChart.Item"] {
        <<struct>>
        id: String
        binIndex: Int
        active: Bool
        type: ItemType
    }
    class HeartRateChart_ItemType["HeartRateChart.ItemType"] {
        <<enum>>
        case sample❨Sample❩
        case range❨SampleRange❩
    }
    class HeartRateChart_Prepared["HeartRateChart.Prepared"] {
        <<struct>>
        activeItems: [Item]
        inactiveItems: [Item]
        valueRange: ClosedRange~UInt8~
        bins: DateBins
        binValueRanges: [Int: ClosedRange~UInt8~]
    }
    class HeartRateChart_PreparedKey["HeartRateChart.PreparedKey"] {
        <<struct>>
        dateRange: ClosedRange~Date~
        sections: ChartSectionsKey
        visibleLength: TimeInterval
    }
    class HeartRateChart_RenderedItemsKey["HeartRateChart.RenderedItemsKey"] {
        <<struct>>
        prepared: PreparedKey
        window: ClosedRange~Date~
    }
    class HeartRateChart_Sample["HeartRateChart.Sample"] {
        <<struct>>
        timestamp: Date
        value: UInt8
    }
    class HeartRateChart_SampleRange["HeartRateChart.SampleRange"] {
        <<struct>>
        timestampRange: ClosedRange~Date~
        valueRange: ClosedRange~UInt8~
        midTimestamp: Date
    }
    class HFlowLayout["HFlowLayout"] {
        <<struct>>
        horizontalSpacing: CGFloat
        verticalSpacing: CGFloat
        alignment: HorizontalAlignment
    }
    class HFlowLayout_Cache["HFlowLayout.Cache"] {
        <<struct>>
        rows: [Row]
    }
    class HFlowLayout_Row["HFlowLayout.Row"] {
        <<struct>>
        items: [SubviewInfo]
        width: CGFloat
        height: CGFloat
        count: Int
    }
    class HFlowLayout_SubviewInfo["HFlowLayout.SubviewInfo"] {
        <<struct>>
        size: CGSize
    }
    class HiddenNavigationTitleViewModifier["HiddenNavigationTitleViewModifier"] {
        <<struct>>
        titleKey: LocalizedStringKey
    }
    class LatestWorkoutCardStyle["LatestWorkoutCardStyle"] {
        <<struct>>
    }
    class LifecycleLoggingViewModifier["LifecycleLoggingViewModifier"] {
        <<struct>>
        logger
        scenePhase
    }
    class ListWorkoutCardStyle["ListWorkoutCardStyle"] {
        <<struct>>
    }
    class ListWorkoutCardStyleView["ListWorkoutCardStyleView"] {
        <<struct>>
        workout: any WorkoutProtocol
        mapWidth: CGFloat?
    }
    class MapOverlayBackground["MapOverlayBackground"] {
        <<struct>>
        shape: S
    }
    class MetricLabeledContentStyle["MetricLabeledContentStyle"] {
        <<struct>>
        size: Size
    }
    class MetricLabeledContentStyle_Size["MetricLabeledContentStyle.Size"] {
        <<enum>>
        labelFont: Font
        contentFont: Font
        case large
        case regular
        case small
    }
    class NavigationLinkButton["NavigationLinkButton"] {
        <<struct>>
        action: ❨❩ → Void
        label: ❨❩ → Label
    }
    class OnShakeViewModifier["OnShakeViewModifier"] {
        <<struct>>
        action: ❨❩ → Void
    }
    class OptionalDatePicker["OptionalDatePicker"] {
        <<struct>>
        date: Date?
        showPopover: Bool
        range: Range?
        defaultValue: Date
        displayedComponents: DatePickerComponents
        labelFormatStyle: Date.FormatStyle
        title: String
        dateBinding: Binding~Date~
    }
    class PageIndicator["PageIndicator"] {
        <<struct>>
        items: [Item]
        selection: Item?
        size: CGFloat
    }
    class Period["Period"] {
        <<enum>>
        case am
        case pm
    }
    class QueriedWorkoutWrapper["QueriedWorkoutWrapper"] {
        <<struct>>
        modelContext
        result: Result~RawWorkout, Error~?
        id: Workout.ID
        content: ❨any WorkoutProtocol❩ → Content
    }
    class SampleChart["SampleChart"] {
        <<struct>>
        internalSelectedDate: Date?
        scrollPosition: Date
        windowStep
        preparedMemo
        renderedSeriesMemo
        sectionedSamples: CategorizedArray~Bool, Sample~
        pauses: [any WorkoutPauseProtocol]
        dateRange: ClosedRange~Date~
        valueLabelKey: LocalizedStringKey
        valueFormatter: MeasurementFormatter
        unit: Unit
        valueAxis: ValueAxis
        zoomLevel: ChartZoomLevel
        selection: Binding~Date?~?
        … 11 more
    }
    class SampleChart_Item["SampleChart.Item"] {
        <<struct>>
        id: Int
        timestamp: Date
        value: Value
    }
    class SampleChart_PauseIndicator["SampleChart.PauseIndicator"] {
        <<struct>>
        id: Int
        number: Int
        startDate: Date
        endDate: Date
    }
    class SampleChart_Prepared["SampleChart.Prepared"] {
        <<struct>>
        inactiveSeriesID: Int
        minimumBulkRange: Value
        series: [Series]
        allItems: [Item]
        pauseIndicators: [PauseIndicator]
        yDomain: ClosedRange~Value~?
        yAxisValues: [Value]?
        pauseIndicatorYRange: ClosedRange~Value~?
    }
    class SampleChart_PreparedKey["SampleChart.PreparedKey"] {
        <<struct>>
        dateRange: ClosedRange~Date~
        sections: ChartSectionsKey
        pauses: [ClosedRange~Date~]
        unit: Unit
        valueAxis: ValueAxis
    }
    class SampleChart_RenderedSeriesKey["SampleChart.RenderedSeriesKey"] {
        <<struct>>
        prepared: PreparedKey
        window: ClosedRange~Date~
        bucketLength: TimeInterval
    }
    class SampleChart_Series["SampleChart.Series"] {
        <<struct>>
        id: Int
        active: Bool
        items: [Item]
    }
    class SampleChart_ValueAxis["SampleChart.ValueAxis"] {
        <<enum>>
        isInverted: Bool
        case standard
        case pace❨per: UnitLength❩
    }
    class ShareSheet["ShareSheet"] {
        <<struct>>
        items: [Any]
        onCompletion: ❨❩ → Void
    }
    class Spacing["Spacing"] {
        <<enum>>
        rawValue: CGFloat
        case extraSmall
        case small
        case regular
        case large
        case extraLarge
    }
    class ThrottledSelectionFeedbackViewModifier["ThrottledSelectionFeedbackViewModifier"] {
        <<struct>>
        lastFeedbackDate: Date
        feedbackCount
        trigger: Trigger?
        minimumInterval: TimeInterval
    }
    class WorkoutChartMetric["WorkoutChartMetric"] {
        <<enum>>
        stringKey: LocalizedStringKey
        case speed
        case pace
        case altitude
        case heartRate
    }
    class WorkoutMap["WorkoutMap"] {
        <<struct>>
        mapScope
        keepUserCentered: Bool
        style: MapStyle
        content: ❨❩ → Content
        position: Binding~MapCameraPosition~
    }
    class WorkoutNotFoundError["WorkoutNotFoundError"] {
        <<struct>>
        errorDescription: String?
    }
    class YearDistanceWidget_MonthlyDistance_Key["YearDistanceWidget.MonthlyDistance.Key"] {
        <<Dashboard>>
    }
    class WorkoutHeartRateDataSampleProtocol["WorkoutHeartRateDataSampleProtocol"] {
        <<Core: model>>
    }
    class WorkoutCardStyle["WorkoutCardStyle"] {
        <<Core: views>>
    }
    class WorkoutProtocol["WorkoutProtocol"] {
        <<Core: model>>
    }
    class RawWorkout["RawWorkout"] {
        <<Core: model>>
    }
    class RouteCluster_ID["RouteCluster.ID"] {
        <<Dashboard>>
    }
    class WorkoutPauseProtocol["WorkoutPauseProtocol"] {
        <<Core: model>>
    }
    AxisGeometryReader *-- AxisGeometryReader_SizeKey
    ChartInteractionGesture --> ChartInteractionGesture_Kind : kind
    ChartInteractionGesture --> ChartInteractionGesture_Phase : action
    ChartInteractionGesture *-- ChartInteractionGesture_Coordinator
    ChartInteractionGesture *-- ChartInteractionGesture_Kind
    ChartInteractionGesture *-- ChartInteractionGesture_Phase
    ChartMemo --> YearDistanceWidget_MonthlyDistance_Key : entry
    ChartSectionsKey --> ChartSectionsKey_Section : sections
    ChartSectionsKey *-- ChartSectionsKey_Section
    ChartSelectionOverlay *-- ChartSelectionOverlay_BubbleLayout
    ChartZoomPicker --> ChartZoomLevel : selection
    CompatibleRegularGlassEffectViewModifier --> HeartRateChart_ClipShape : clipShape
    GreetingText *-- GreetingText_Schedule
    HeartRateChart --> WorkoutHeartRateDataSampleProtocol : sectionedSamples
    HeartRateChart --> ChartZoomLevel : zoomLevel
    HeartRateChart --> HeartRateChart_PreparedKey : preparedKey
    HeartRateChart --> HeartRateChart_Prepared : prepared
    HeartRateChart --> HeartRateChart_Item : renderedItems
    HeartRateChart *-- HeartRateChart_ClipShape
    HeartRateChart_Item --> HeartRateChart_ItemType : type
    HeartRateChart *-- HeartRateChart_Item
    HeartRateChart *-- HeartRateChart_ItemType
    HeartRateChart_Prepared --> HeartRateChart_Item : activeItems
    HeartRateChart *-- HeartRateChart_Prepared
    HeartRateChart_PreparedKey --> ChartSectionsKey : sections
    HeartRateChart *-- HeartRateChart_PreparedKey
    HeartRateChart_RenderedItemsKey --> HeartRateChart_PreparedKey : prepared
    HeartRateChart *-- HeartRateChart_RenderedItemsKey
    HeartRateChart *-- HeartRateChart_Sample
    HeartRateChart *-- HeartRateChart_SampleRange
    HFlowLayout_Cache --> HFlowLayout_Row : rows
    HFlowLayout *-- HFlowLayout_Cache
    HFlowLayout_Row --> HFlowLayout_SubviewInfo : items
    HFlowLayout *-- HFlowLayout_Row
    HFlowLayout *-- HFlowLayout_SubviewInfo
    LatestWorkoutCardStyle ..|> WorkoutCardStyle
    ListWorkoutCardStyle ..|> WorkoutCardStyle
    ListWorkoutCardStyleView --> WorkoutProtocol : workout
    MetricLabeledContentStyle --> MetricLabeledContentStyle_Size : size
    MetricLabeledContentStyle *-- MetricLabeledContentStyle_Size
    PageIndicator --> HeartRateChart_Item : items
    QueriedWorkoutWrapper --> RawWorkout : result
    QueriedWorkoutWrapper --> RouteCluster_ID : id
    QueriedWorkoutWrapper --> WorkoutProtocol : content
    SampleChart --> HeartRateChart_Sample : sectionedSamples
    SampleChart --> WorkoutPauseProtocol : pauses
    SampleChart --> SampleChart_ValueAxis : valueAxis
    SampleChart --> ChartZoomLevel : zoomLevel
    SampleChart --> HeartRateChart_PreparedKey : preparedKey
    SampleChart --> HeartRateChart_Prepared : prepared
    SampleChart --> SampleChart_Series : renderedSeries
    SampleChart --> HeartRateChart_Item : selectedItem
    SampleChart *-- SampleChart_Item
    SampleChart *-- SampleChart_PauseIndicator
    SampleChart_Prepared --> SampleChart_Series : series
    SampleChart_Prepared --> HeartRateChart_Item : allItems
    SampleChart_Prepared --> SampleChart_PauseIndicator : pauseIndicators
    SampleChart *-- SampleChart_Prepared
    SampleChart_PreparedKey --> ChartSectionsKey : sections
    SampleChart_PreparedKey --> SampleChart_ValueAxis : valueAxis
    SampleChart *-- SampleChart_PreparedKey
    SampleChart_RenderedSeriesKey --> HeartRateChart_PreparedKey : prepared
    SampleChart *-- SampleChart_RenderedSeriesKey
    SampleChart_Series --> HeartRateChart_Item : items
    SampleChart *-- SampleChart_Series
    SampleChart *-- SampleChart_ValueAxis
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`ActionButton`](../../App/Shared/Views/ActionButton.swift) | struct | View | – |
| [`ActionButtonStyle`](../../App/Shared/Views/Styles/ActionButtonStyle.swift) | struct | PrimitiveButtonStyle | – |
| [`ActionProminentButtonStyle`](../../App/Shared/Views/Styles/ActionProminentButtonStyle.swift) | struct | PrimitiveButtonStyle | – |
| [`AttentionBadge`](../../App/Shared/Views/AttentionBadge.swift) | struct | View | – |
| [`AxisGeometryReader`](../../App/Shared/Views/AxisGeometryReader.swift) | struct | View | – |
| [`AxisGeometryReader.SizeKey`](../../App/Shared/Views/AxisGeometryReader.swift) | struct | PreferenceKey | – |
| [`BackgroundBlackoutGradient`](../../App/Shared/Views/BackgroundBlackoutGradient.swift) | struct | View | – |
| [`ChartInteractionGesture`](../../App/Shared/Views/Charts/ChartInteractionGesture.swift) | struct | UIGestureRecognizerRepresentable | A chart gesture backed by a UIKit recognizer so that it can coexist with an enclosing scroll view. |
| [`ChartInteractionGesture.Coordinator`](../../App/Shared/Views/Charts/ChartInteractionGesture.swift) | class | NSObject, UIGestureRecognizerDelegate | – |
| [`ChartInteractionGesture.Kind`](../../App/Shared/Views/Charts/ChartInteractionGesture.swift) | enum | – | – |
| [`ChartInteractionGesture.Phase`](../../App/Shared/Views/Charts/ChartInteractionGesture.swift) | enum | – | – |
| [`ChartMemo`](../../App/Shared/Views/Charts/ChartMemo.swift) | class | – | Single entry cache for values derived from chart data, so they are only recomputed when their inputs change. |
| [`ChartSectionsKey`](../../App/Shared/Views/Charts/ChartSectionsKey.swift) | struct | Equatable | Cheap identity of sectioned chart data, derived from the section boundaries instead of every sample. |
| [`ChartSectionsKey.Section`](../../App/Shared/Views/Charts/ChartSectionsKey.swift) | struct | Equatable | – |
| [`ChartSelectionBubble`](../../App/Shared/Views/Charts/ChartSelectionBubble.swift) | struct | View | – |
| [`ChartSelectionOverlay`](../../App/Shared/Views/Charts/ChartSelectionOverlay.swift) | struct | View | Positions a selection bubble above the chart, horizontally at the selected date, drawn over surrounding content. |
| [`ChartSelectionOverlay.BubbleLayout`](../../App/Shared/Views/Charts/ChartSelectionOverlay.swift) | struct | Layout | – |
| [`ChartTimeAxis`](../../App/Shared/Views/Charts/ChartTimeAxis.swift) | enum | – | Formats chart time axes as time elapsed since the start of the plotted range. |
| [`ChartWindow`](../../App/Shared/Views/Charts/ChartWindow.swift) | struct | Equatable | The part of a horizontally scrolling chart that is rendered, covering the visible domain with a margin on both sides. |
| [`ChartZoomLevel`](../../App/Shared/Views/Charts/ChartZoomLevel.swift) | enum | Hashable, Identifiable | – |
| [`ChartZoomPicker`](../../App/Shared/Views/Charts/ChartZoomPicker.swift) | struct | View | – |
| [`CloseToolbarItemViewModifier`](../../App/Shared/Views/Modifiers/CloseToolbarItemViewModifier.swift) | struct | ViewModifier | – |
| [`CompatibleRegularGlassEffectViewModifier`](../../App/Shared/Views/Modifiers/CompatibleGlassEffectViewModifier.swift) | struct | ViewModifier | – |
| [`CornerRadius`](../../App/Shared/Views/Constants/CornerRadius.swift) | enum | CGFloat | – |
| [`CustomBottomSafeAreaBarViewModifier`](../../App/Shared/Views/Modifiers/CustomBottomSafeAreaBarViewModifier.swift) | struct | ViewModifier | – |
| [`DateOffsetPicker`](../../App/Shared/Views/DateOffsetPicker.swift) | struct | View | – |
| [`DynamicSheetViewModifier`](../../App/Shared/Views/Modifiers/DynamicSheetViewModifier.swift) | struct | ViewModifier | – |
| [`ErrorNotice`](../../App/Shared/Views/ErrorNotice.swift) | struct | View | – |
| [`EstimatedTimeRemainingText`](../../App/Shared/Views/EstimatedTimeRemainingText.swift) | struct | View | – |
| [`GreetingText`](../../App/Shared/Views/GreetingText.swift) | struct | View | – |
| [`GreetingText.Schedule`](../../App/Shared/Views/GreetingText.swift) | struct | TimelineSchedule | – |
| [`HeartRateChart`](../../App/Shared/Views/Charts/HeartRateChart.swift) | struct | View | – |
| [`HeartRateChart.ClipShape`](../../App/Shared/Views/Charts/HeartRateChart.swift) | struct | Shape | – |
| [`HeartRateChart.Item`](../../App/Shared/Views/Charts/HeartRateChart.swift) | struct | Identifiable | – |
| [`HeartRateChart.ItemType`](../../App/Shared/Views/Charts/HeartRateChart.swift) | enum | – | – |
| [`HeartRateChart.Prepared`](../../App/Shared/Views/Charts/HeartRateChart.swift) | struct | – | – |
| [`HeartRateChart.PreparedKey`](../../App/Shared/Views/Charts/HeartRateChart.swift) | struct | Equatable | – |
| [`HeartRateChart.RenderedItemsKey`](../../App/Shared/Views/Charts/HeartRateChart.swift) | struct | Equatable | – |
| [`HeartRateChart.Sample`](../../App/Shared/Views/Charts/HeartRateChart.swift) | struct | – | – |
| [`HeartRateChart.SampleRange`](../../App/Shared/Views/Charts/HeartRateChart.swift) | struct | – | – |
| [`HFlowLayout`](../../App/Shared/Views/Layouts/HFlowLayout.swift) | struct | Layout | – |
| [`HFlowLayout.Cache`](../../App/Shared/Views/Layouts/HFlowLayout.swift) | struct | – | – |
| [`HFlowLayout.Row`](../../App/Shared/Views/Layouts/HFlowLayout.swift) | struct | Equatable | – |
| [`HFlowLayout.SubviewInfo`](../../App/Shared/Views/Layouts/HFlowLayout.swift) | struct | Equatable | – |
| [`HiddenNavigationTitleViewModifier`](../../App/Shared/Views/Modifiers/HiddenNavigationTitleViewModifier.swift) | struct | ViewModifier | – |
| [`LatestWorkoutCardStyle`](../../App/Shared/Views/Styles/LatestWorkoutCardStyle.swift) | struct | WorkoutCardStyle | – |
| [`LifecycleLoggingViewModifier`](../../App/Shared/Views/Modifiers/LifecycleLoggingViewModifier.swift) | struct | ViewModifier | – |
| [`ListWorkoutCardStyle`](../../App/Shared/Views/Styles/ListWorkoutCardStyle.swift) | struct | WorkoutCardStyle | – |
| [`ListWorkoutCardStyleView`](../../App/Shared/Views/Styles/ListWorkoutCardStyle.swift) | struct | View | – |
| [`MapOverlayBackground`](../../App/Shared/Views/MapOverlayBackground.swift) | struct | View | – |
| [`MetricLabeledContentStyle`](../../App/Shared/Views/Styles/MetricLabeledContentStyle.swift) | struct | LabeledContentStyle | – |
| [`MetricLabeledContentStyle.Size`](../../App/Shared/Views/Styles/MetricLabeledContentStyle.swift) | enum | – | – |
| [`NavigationLinkButton`](../../App/Shared/Views/NavigationLinkButton.swift) | struct | View | – |
| [`OnShakeViewModifier`](../../App/Shared/Views/Modifiers/OnShakeViewModifier.swift) | struct | ViewModifier | – |
| [`OptionalDatePicker`](../../App/Shared/Views/OptionalDatePicker.swift) | struct | View | – |
| [`PageIndicator`](../../App/Shared/Views/PageIndicator.swift) | struct | View | – |
| [`Period`](../../App/Shared/Views/ExactTimePicker.swift) | enum | Hashable | – |
| [`QueriedWorkoutWrapper`](../../App/Shared/Views/QueriedWorkoutWrapper.swift) | struct | View | – |
| [`SampleChart`](../../App/Shared/Views/Charts/SampleChart.swift) | struct | View | – |
| [`SampleChart.Item`](../../App/Shared/Views/Charts/SampleChart.swift) | struct | Identifiable | – |
| [`SampleChart.PauseIndicator`](../../App/Shared/Views/Charts/SampleChart.swift) | struct | Identifiable | – |
| [`SampleChart.Prepared`](../../App/Shared/Views/Charts/SampleChart.swift) | struct | – | – |
| [`SampleChart.PreparedKey`](../../App/Shared/Views/Charts/SampleChart.swift) | struct | Equatable | – |
| [`SampleChart.RenderedSeriesKey`](../../App/Shared/Views/Charts/SampleChart.swift) | struct | Equatable | – |
| [`SampleChart.Series`](../../App/Shared/Views/Charts/SampleChart.swift) | struct | Identifiable | – |
| [`SampleChart.ValueAxis`](../../App/Shared/Views/Charts/SampleChart.swift) | enum | Equatable | – |
| [`ShareSheet`](../../App/Shared/Views/ShareSheet.swift) | struct | UIViewControllerRepresentable | – |
| [`Spacing`](../../App/Shared/Views/Constants/Spacing.swift) | enum | CGFloat | – |
| [`ThrottledSelectionFeedbackViewModifier`](../../App/Shared/Views/Modifiers/ThrottledSelectionFeedbackViewModifier.swift) | struct | ViewModifier | – |
| [`WorkoutChartMetric`](../../App/Shared/Views/Charts/WorkoutChartMetric.swift) | enum | CaseIterable, Hashable | – |
| [`WorkoutMap`](../../App/Shared/Views/WorkoutMap.swift) | struct | View | – |
| [`WorkoutNotFoundError`](../../App/Shared/Views/QueriedWorkoutWrapper.swift) | struct | LocalizedError | – |
