//
// OutRun
// Copyright (C) 2026 Tim Fraedrich
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program. If not, see https://www.gnu.org/licenses/.
//

import Charts
import OutRunCore
import SwiftUI

struct SampleChart<Value: BinaryFloatingPoint & Plottable>: View {
    
    typealias Sample = (timestamp: Date, value: Value)
    
    @State private var internalSelectedDate: Date?
    @State private var scrollPosition: Date
    @State private var windowStep = 0
    @State private var preparedMemo = ChartMemo<PreparedKey, Prepared>()
    @State private var renderedSeriesMemo = ChartMemo<RenderedSeriesKey, [Series]>()
    
    private let sectionedSamples: CategorizedArray<Bool, Sample>
    private let pauses: [any WorkoutPauseProtocol]
    private let dateRange: ClosedRange<Date>
    private let valueLabelKey: LocalizedStringKey
    private let valueFormatter: MeasurementFormatter
    private let unit: Unit
    private let valueAxis: ValueAxis
    private let zoomLevel: ChartZoomLevel
    private let selection: Binding<Date?>?
    private let onTap: (() -> Void)?
    
    private var duration: TimeInterval { max(dateRange.lowerBound.distance(to: dateRange.upperBound), 1) }
    private var visibleLength: TimeInterval { zoomLevel.visibleLength(for: duration) }
    private var isScrollable: Bool { visibleLength < duration }
    private var preparedKey: PreparedKey {
        PreparedKey(
            dateRange: dateRange,
            sections: ChartSectionsKey(sectionedSamples, timestamp: \.timestamp),
            pauses: pauses.map { $0.startDate...$0.endDate },
            unit: unit,
            valueAxis: valueAxis
        )
    }
    /// - note: Derived from the samples once per change of the input data instead of on every view update, e.g. while scrubbing
    ///   updates the selection of a parent.
    private var prepared: Prepared {
        preparedMemo.value(for: preparedKey) {
            Prepared(sectionedSamples: sectionedSamples, dateRange: dateRange, pauses: pauses, valueAxis: valueAxis)
        }
    }
    private var renderedWindow: ClosedRange<Date> {
        guard isScrollable else { return dateRange }
        return ChartWindow(dateRange: dateRange, visibleLength: visibleLength, step: windowStep).range
    }
    /// The series limited to the rendered window and reduced to the resolution of the plot, as Charts gets slow with thousands of marks.
    private var renderedSeries: [Series] {
        let window = renderedWindow
        let bucketLength = visibleLength / 150
        let key = RenderedSeriesKey(prepared: preparedKey, window: window, bucketLength: bucketLength)
        return renderedSeriesMemo.value(for: key) {
            prepared.series.compactMap { series in
                let items = Self.reduced(series.items, in: window, bucketLength: bucketLength, origin: dateRange.lowerBound)
                return items.isEmpty ? nil : Series(id: series.id, active: series.active, items: items)
            }
        }
    }
    private var selectedDate: Date? {
        get { selection?.wrappedValue ?? internalSelectedDate }
        nonmutating set {
            if let selection {
                selection.wrappedValue = newValue
            } else {
                internalSelectedDate = newValue
            }
        }
    }
    private var selectedDateBinding: Binding<Date?> {
        Binding { selectedDate } set: { selectedDate = $0 }
    }
    private var selectedItem: Item? {
        let allItems = prepared.allItems
        guard let selectedDate, !allItems.isEmpty else { return nil }
        let index = allItems.binarySearch { $0.timestamp < selectedDate }
        let candidates = [allItems[safeIndex: index - 1], allItems[safeIndex: index]].compactMap { $0 }
        return candidates.min { abs($0.timestamp.distance(to: selectedDate)) < abs($1.timestamp.distance(to: selectedDate)) }
    }
    
    var body: some View {
        scrollableChart
            .chartLegend(.hidden)
            .chartForegroundStyleScale(mapping: seriesColor)
            .chartXScale(domain: dateRange)
            .chartXAxis {
                AxisMarks(values: ChartTimeAxis.values(in: dateRange, visibleLength: visibleLength, window: renderedWindow)) { value in
                    AxisGridLine()
                    if let date = value.as(Date.self) {
                        AxisValueLabel {
                            Text(verbatim: ChartTimeAxis.label(for: date, in: dateRange))
                        }
                    }
                }
            }
            .chartOverlay { proxy in
                ChartSelectionOverlay(
                    proxy: proxy,
                    selectedDate: selectedItem?.timestamp,
                    handlesGestures: !isScrollable,
                    selection: selectedDateBinding,
                    dateRange: dateRange,
                    onTap: onTap
                ) {
                    if let selectedItem {
                        ChartSelectionBubble(
                            time: ChartTimeAxis.preciseLabel(for: selectedItem.timestamp, in: dateRange),
                            value: valueText(for: selectedItem.value)
                        )
                    }
                }
            }
            .throttledSelectionFeedback(trigger: selectedItem?.id)
            .onChange(of: visibleLength) { oldValue, newValue in
                let center = scrollPosition.addingTimeInterval(oldValue / 2)
                scrollPosition = clampedScrollPosition(center.addingTimeInterval(-newValue / 2), visibleLength: newValue)
            }
            .onChange(of: scrollPosition) { _, newValue in
                let step = ChartWindow.step(for: newValue, in: dateRange, visibleLength: visibleLength)
                if step != windowStep {
                    windowStep = step
                }
            }
    }
    
    @ViewBuilder private var scrollableChart: some View {
        if isScrollable {
            chart
                .chartScrollableAxes(.horizontal)
                .chartXVisibleDomain(length: visibleLength)
                .chartScrollPosition(x: $scrollPosition)
                .chartXSelection(value: selectedDateBinding)
        } else {
            chart
        }
    }
    
    @ViewBuilder private var chart: some View {
        if let yDomain = prepared.yDomain {
            if let yAxisValues = prepared.yAxisValues {
                Chart(content: chartContent)
                    .chartYScale(domain: yDomain)
                    .chartYAxis {
                        AxisMarks(values: yAxisValues) { value in
                            AxisGridLine()
                            AxisTick()
                            if let plottedValue = value.as(Value.self) {
                                AxisValueLabel {
                                    Text(verbatim: axisLabel(for: plottedValue))
                                }
                            }
                        }
                    }
            } else {
                Chart(content: chartContent)
                    .chartYScale(domain: yDomain)
            }
        } else {
            Chart(content: chartContent)
        }
    }
    
    @ChartContentBuilder private func chartContent() -> some ChartContent {
        seriesContent
        pauseIndicatorContent
        selectionContent
    }
    
    @ChartContentBuilder private var seriesContent: some ChartContent {
        ForEach(renderedSeries) { series in
            ForEach(series.items) { item in
                LineMark(x: .value("timestamp", item.timestamp), y: .value(valueLabelKey, item.value))
                    .foregroundStyle(by: .value("series", series.id))
                    .zIndex(series.active ? 1 : 0)
            }
        }
    }
    
    @ChartContentBuilder private var pauseIndicatorContent: some ChartContent {
        if let pauseIndicatorYRange = prepared.pauseIndicatorYRange {
            ForEach(prepared.pauseIndicators) { indicator in
                RectangleMark(
                    xStart: .value("pause_start", indicator.startDate),
                    xEnd: .value("pause_end", indicator.endDate),
                    yStart: .value(valueLabelKey, pauseIndicatorYRange.lowerBound),
                    yEnd: .value(valueLabelKey, pauseIndicatorYRange.upperBound)
                )
                .clipShape(.capsule)
                .foregroundStyle(.gray)
                .annotation(position: .overlay) {
                    Text(verbatim: "\(indicator.number)")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(.white)
                }
            }
        }
    }
    
    @ChartContentBuilder private var selectionContent: some ChartContent {
        if let selectedItem {
            RuleMark(x: .value("selected_value", selectedItem.timestamp))
                .foregroundStyle(.gray.opacity(0.6))
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 2]))
            PointMark(
                x: .value("selected_timestamp", selectedItem.timestamp),
                y: .value(valueLabelKey, selectedItem.value)
            )
            .symbolSize(60)
            .foregroundStyle(.tint)
        }
    }
    
    private func seriesColor(_ plottable: Int) -> AnyShapeStyle {
        if plottable != Prepared.inactiveSeriesID {
            AnyShapeStyle(.tint)
        } else {
            AnyShapeStyle(.gray.opacity(0.5))
        }
    }
    
    /// Keeps the lowest and highest value per bucket in chronological order, which preserves peaks while limiting the number of marks.
    /// Buckets are anchored to the origin so the reduced line does not change shape while the window moves.
    private static func reduced(_ items: [Item], in window: ClosedRange<Date>, bucketLength: TimeInterval, origin: Date) -> [Item] {
        // include one item beyond each edge so the line continues out of the window
        let lowerIndex = max(items.binarySearch { $0.timestamp < window.lowerBound } - 1, items.startIndex)
        let upperIndex = min(items.binarySearch { $0.timestamp <= window.upperBound } + 1, items.endIndex)
        guard lowerIndex < upperIndex else { return [] }
        guard bucketLength > 0 else { return Array(items[lowerIndex..<upperIndex]) }
        var result: [Item] = []
        var bucket: Int?
        var minimum: Item?
        var maximum: Item?
        func flush() {
            guard let minimum, let maximum else { return }
            if minimum.id == maximum.id {
                result.append(minimum)
            } else if minimum.timestamp < maximum.timestamp {
                result.append(contentsOf: [minimum, maximum])
            } else {
                result.append(contentsOf: [maximum, minimum])
            }
        }
        for item in items[lowerIndex..<upperIndex] {
            let itemBucket = Int((origin.distance(to: item.timestamp) / bucketLength).rounded(.down))
            if itemBucket != bucket {
                flush()
                bucket = itemBucket
                minimum = item
                maximum = item
            } else {
                if let current = minimum, item.value < current.value { minimum = item }
                if let current = maximum, item.value > current.value { maximum = item }
            }
        }
        flush()
        return result
    }
    
    private func clampedScrollPosition(_ position: Date, visibleLength: TimeInterval) -> Date {
        let maximum = dateRange.upperBound.addingTimeInterval(-visibleLength)
        guard maximum > dateRange.lowerBound else { return dateRange.lowerBound }
        return min(max(position, dateRange.lowerBound), maximum)
    }
    
    /// - Parameters:
    ///   - unit: The unit the sample values are expressed in, used to format the selected value.
    ///   - valueAxis: How the values are plotted and labelled.
    ///   - zoomLevel: Any level narrower than the whole date range makes the chart scroll horizontally.
    ///   - selection: Defaults to selection state internal to the chart.
    ///   - onTap: Called when the chart is tapped without scrubbing. Only available while the chart shows the whole date range.
    init(
        _ valueLabelKey: LocalizedStringKey,
        unit: Unit,
        valueAxis: ValueAxis = .standard,
        sectionedSamples: CategorizedArray<Bool, Sample>,
        dateRange: ClosedRange<Date>,
        pauses: [any WorkoutPauseProtocol] = [],
        zoomLevel: ChartZoomLevel = .whole,
        selection: Binding<Date?>? = nil,
        onTap: (() -> Void)? = nil
    ) {
        self.selection = selection
        self.onTap = onTap
        self.zoomLevel = zoomLevel
        self.unit = unit
        self.valueAxis = valueAxis
        let valueFormatter = MeasurementFormatter()
        valueFormatter.unitOptions = .providedUnit
        valueFormatter.unitStyle = .medium
        valueFormatter.numberFormatter.maximumFractionDigits = 1
        self.valueFormatter = valueFormatter
        self.sectionedSamples = sectionedSamples
        self.pauses = pauses
        self.dateRange = dateRange
        self.valueLabelKey = valueLabelKey
        self._scrollPosition = State(initialValue: dateRange.lowerBound)
    }
    
    init(
        _ valueLabelKey: LocalizedStringKey,
        unit: Unit,
        valueAxis: ValueAxis = .standard,
        samples: [Sample],
        dateRange: ClosedRange<Date>,
        pauses: [any WorkoutPauseProtocol] = [],
        zoomLevel: ChartZoomLevel = .whole,
        selection: Binding<Date?>? = nil,
        onTap: (() -> Void)? = nil
    ) {
        self.init(
            valueLabelKey,
            unit: unit,
            valueAxis: valueAxis,
            sectionedSamples: [(true, samples)],
            dateRange: dateRange,
            pauses: pauses,
            zoomLevel: zoomLevel,
            selection: selection,
            onTap: onTap
        )
    }
    
    // MARK: Value Axis
    
    enum ValueAxis: Equatable {
        /// The values are plotted as provided, larger values higher up.
        case standard
        /// The values are paces in seconds per the provided distance unit. As a smaller pace means faster, they are plotted inverted so a
        /// faster pace is shown higher up, and labelled as minutes and seconds. Since the pace grows towards infinity when slowing down, the
        /// value range is based on the bulk of the paces instead of the extremes, which are clamped to the edge of the chart.
        case pace(per: UnitLength)
        
        var isInverted: Bool {
            if case .pace = self { true } else { false }
        }
    }
    
    /// Formats a plotted value for the selection.
    private func valueText(for plottedValue: Value) -> String {
        switch valueAxis {
        case .standard:
            valueFormatter.string(from: Measurement(value: Double(plottedValue), unit: unit))
        case .pace(let distanceUnit):
            "\(Self.formattedDuration(Double(-plottedValue))) /\(distanceUnit.symbol)"
        }
    }
    
    /// Formats a plotted value for the labels of the value axis.
    private func axisLabel(for plottedValue: Value) -> String {
        switch valueAxis {
        case .standard:
            valueFormatter.numberFormatter.string(from: NSNumber(value: Double(plottedValue))) ?? ""
        case .pace:
            Self.formattedDuration(Double(-plottedValue))
        }
    }
    
    private static func formattedDuration(_ seconds: Double) -> String {
        guard seconds.isFinite, seconds >= 0 else { return "--" }
        let totalSeconds = Int(seconds.rounded())
        let remainingSeconds = totalSeconds % 60
        return "\(totalSeconds / 60):\(remainingSeconds < 10 ? "0" : "")\(remainingSeconds)"
    }
    
    private struct Prepared {
        
        static var inactiveSeriesID: Int { 0 }
        /// The smallest value range of a chart with a value range based on the bulk of the values, e.g. 20 seconds of pace.
        static var minimumBulkRange: Value { 20 }
        
        let series: [Series]
        let allItems: [Item]
        let pauseIndicators: [PauseIndicator]
        let yDomain: ClosedRange<Value>?
        /// The values to mark on the value axis, `nil` to let the chart determine them.
        let yAxisValues: [Value]?
        let pauseIndicatorYRange: ClosedRange<Value>?
        
        init(
            sectionedSamples: CategorizedArray<Bool, Sample>,
            dateRange: ClosedRange<Date>,
            pauses: [any WorkoutPauseProtocol],
            valueAxis: ValueAxis
        ) {
            let isInverted = valueAxis.isInverted
            /// - returns: The value as plotted on the chart, `nil` for invalid values.
            func plotted(_ value: Value) -> Value? {
                guard value >= Value.zero else { return nil }
                return isInverted ? -value : value
            }
            // we add all samples to an inactive series to have a continuous line in the background
            let allSamples = sectionedSamples.flatMap { $0.elements }.sorted(using: KeyPathComparator(\.timestamp))
            let plottedItems: [Item] = allSamples.enumerated().compactMap { index, sample in
                guard let value = plotted(sample.value) else { return nil }
                return .init(id: index, timestamp: sample.timestamp, value: value)
            }
            var plottedActiveSections: [[Item]] = []
            for (active, samples) in sectionedSamples where active {
                let items: [Item] = samples.enumerated().compactMap { index, sample in
                    guard let value = plotted(sample.value) else { return nil }
                    return .init(id: index, timestamp: sample.timestamp, value: value)
                }
                plottedActiveSections.append(items)
            }
            
            // inverted values are paces, which need a range based on the bulk of the values
            let activeValues = plottedActiveSections.flatMap { items in items.map(\.value) }
            let bulkRange: ClosedRange<Value>? = if isInverted {
                Self.bulkRange(of: activeValues.isEmpty ? plottedItems.map(\.value) : activeValues)
            } else {
                nil
            }
            func clamped(_ items: [Item]) -> [Item] {
                guard let bulkRange else { return items }
                return items.map { item in
                    .init(id: item.id, timestamp: item.timestamp, value: min(max(item.value, bulkRange.lowerBound), bulkRange.upperBound))
                }
            }
            
            let validItems = clamped(plottedItems)
            let inactiveSeries: Series = .init(id: Self.inactiveSeriesID, active: false, items: validItems)
            let activeSeries: [Series] = plottedActiveSections.enumerated().map { index, items in
                .init(id: index + 1, active: true, items: clamped(items))
            }
            self.series = [inactiveSeries] + activeSeries
            self.allItems = validItems
            
            let numberedPauses = pauses
                .sorted(using: KeyPathComparator(\.startDate))
                .enumerated()
                .map { index, pause in
                    PauseIndicator(
                        number: index + 1,
                        startDate: max(pause.startDate, dateRange.lowerBound),
                        endDate: min(pause.endDate, dateRange.upperBound)
                    )
                }
                .filter { $0.startDate < $0.endDate }
            self.pauseIndicators = numberedPauses
            
            let values = validItems.map(\.value)
            let lowestValue = bulkRange?.lowerBound ?? values.min()
            let highestValue = bulkRange?.upperBound ?? values.max()
            if var minValue = lowestValue, var maxValue = highestValue, maxValue > minValue {
                var dataRange = maxValue - minValue
                minValue -= dataRange * 0.10
                maxValue += dataRange * 0.10
                dataRange = maxValue - minValue
                self.yAxisValues = isInverted ? Self.durationAxisValues(in: minValue...maxValue) : nil
                if numberedPauses.isEmpty {
                    self.yDomain = minValue...maxValue
                    self.pauseIndicatorYRange = nil
                } else {
                    let indicatorPaddingBottom: Value = dataRange * 0.04
                    let indicatorHeight: Value = dataRange * 0.10
                    let indicatorBottom = maxValue + indicatorPaddingBottom
                    let indicatorTop = indicatorBottom + indicatorHeight
                    self.yDomain = minValue...indicatorTop
                    self.pauseIndicatorYRange = indicatorBottom...indicatorTop
                }
            } else {
                self.yDomain = nil
                self.yAxisValues = nil
                self.pauseIndicatorYRange = nil
            }
        }
        
        /// - returns: The range between the 5th and the 95th percentile of the values, widened to ``minimumBulkRange`` if needed.
        private static func bulkRange(of values: [Value]) -> ClosedRange<Value>? {
            guard !values.isEmpty else { return nil }
            let sortedValues = values.sorted()
            let lastIndex = Double(sortedValues.count - 1)
            var lowerBound = sortedValues[Int((lastIndex * 0.05).rounded())]
            var upperBound = sortedValues[Int((lastIndex * 0.95).rounded())]
            if upperBound - lowerBound < minimumBulkRange {
                let center = (lowerBound + upperBound) / 2
                lowerBound = center - minimumBulkRange / 2
                upperBound = center + minimumBulkRange / 2
            }
            return lowerBound...upperBound
        }
        
        /// - returns: Values in seconds on round durations (e.g. every 15 seconds or every minute), at most five in the provided range.
        private static func durationAxisValues(in range: ClosedRange<Value>) -> [Value] {
            let length = Double(range.upperBound - range.lowerBound)
            let steps: [Double] = [5, 10, 15, 20, 30, 60, 120, 300, 600, 1200]
            let step = steps.first { length / $0 <= 4 } ?? 1800
            let firstValue = (Double(range.lowerBound) / step).rounded(.up) * step
            return stride(from: firstValue, through: Double(range.upperBound), by: step).map { Value($0) }
        }
    }
    
    private struct PreparedKey: Equatable {
        let dateRange: ClosedRange<Date>
        let sections: ChartSectionsKey
        let pauses: [ClosedRange<Date>]
        let unit: Unit
        let valueAxis: ValueAxis
    }
    
    private struct RenderedSeriesKey: Equatable {
        let prepared: PreparedKey
        let window: ClosedRange<Date>
        let bucketLength: TimeInterval
    }
    
    private struct Series: Identifiable {
        let id: Int
        let active: Bool
        let items: [Item]
    }
    
    private struct Item: Identifiable {
        let id: Int
        let timestamp: Date
        let value: Value
    }
    
    private struct PauseIndicator: Identifiable {
        var id: Int { number }
        let number: Int
        let startDate: Date
        let endDate: Date
    }
}
