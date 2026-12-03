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
import MapKit
import JoesWorkoutAppCore
import SwiftUI

/// Everything the shareable workout images show, taken from a workout once so the images can be rendered without it.
struct WorkoutShareContent {

    /// A point of the pace or speed chart.
    struct ChartSample: Identifiable {
        let id: Int
        /// Seconds since the start of the route.
        let offset: TimeInterval
        /// Higher is faster: the speed, or the negated pace so the pace chart reads inverted like the one in the app.
        let value: Double
    }

    let workoutID: UUID
    let type: WorkoutType
    let startDate: Date
    let distance: WorkoutMetric.ValueRepresentation?
    let duration: WorkoutMetric.ValueRepresentation?
    let pace: WorkoutMetric.ValueRepresentation?
    let speed: WorkoutMetric.ValueRepresentation?
    let energy: WorkoutMetric.ValueRepresentation?
    /// The unit the pace is given in, e.g. "/km".
    let paceUnitSymbol: String
    /// The route as recorded.
    let coordinates: [CLLocationCoordinate2D]
    /// The shape of the route, scaled into the unit square with north up.
    let routeShape: [CGPoint]
    /// The width divided by the height of the route's bounding box.
    let routeAspectRatio: CGFloat
    let chartSamples: [ChartSample]
    /// Whether ``chartSamples`` show the pace; otherwise they show the speed.
    let chartShowsPace: Bool

    var hasRoute: Bool { routeShape.count > 1 }

    /// The primary pace-or-speed figure for the sport.
    var primaryRate: (label: String, value: WorkoutMetric.ValueRepresentation?, suffix: String?) {
        if type.prefersSpeed {
            (WorkoutMetric.averageSpeed.description(for: type), speed, nil)
        } else {
            (WorkoutMetric.pace.description(for: type), pace, paceUnitSymbol)
        }
    }

    @MainActor
    init(workout: any WorkoutProtocol, distanceUnit: UnitLength) {
        self.workoutID = workout.id
        self.type = workout.type
        self.startDate = workout.startDate
        self.distance = WorkoutMetric.distance.value(for: workout)
        self.duration = WorkoutMetric.activeDuration.value(for: workout)
        self.pace = workout.distance > 0 ? WorkoutMetric.pace.value(for: workout) : nil
        self.speed = workout.distance > 0 ? WorkoutMetric.averageSpeed.value(for: workout) : nil
        self.energy = WorkoutMetric.energy.value(for: workout)
        self.paceUnitSymbol = "/" + distanceUnit.symbol

        let route = workout.route.sorted { $0.timestamp < $1.timestamp }
        self.coordinates = route.map(\.coordinate)
        let shape = Self.shape(of: coordinates)
        self.routeShape = shape.points
        self.routeAspectRatio = shape.aspectRatio
        self.chartShowsPace = workout.type.showsPaceChart
        self.chartSamples = Self.chartSamples(
            speeds: route.compactMap { sample in sample.validatedSpeed.map { (sample.timestamp, Double($0)) } },
            asPace: chartShowsPace
        )
    }

    // MARK: Calculation

    /// - returns: The route scaled into the unit square, keeping at most 600 points, and the aspect ratio of its bounding box.
    private static func shape(of coordinates: [CLLocationCoordinate2D]) -> (points: [CGPoint], aspectRatio: CGFloat) {
        guard coordinates.count > 1 else { return ([], 1) }
        let stride = max(coordinates.count / 600, 1)
        var mapPoints = Swift.stride(from: 0, to: coordinates.count, by: stride).map { MKMapPoint(coordinates[$0]) }
        if let last = coordinates.last { mapPoints.append(MKMapPoint(last)) }
        let xs = mapPoints.map(\.x)
        let ys = mapPoints.map(\.y)
        guard let minX = xs.min(), let maxX = xs.max(), let minY = ys.min(), let maxY = ys.max() else { return ([], 1) }
        let width = max(maxX - minX, 1)
        let height = max(maxY - minY, 1)
        let points: [CGPoint] = mapPoints.map { (point: MKMapPoint) -> CGPoint in
            CGPoint(x: (point.x - minX) / width, y: (point.y - minY) / height)
        }
        return (points, CGFloat(width / height))
    }

    /// Averages the speeds into up to 48 slices of time and drops the extremes, which keeps the chart's shape readable at a glance.
    private static func chartSamples(speeds: [(Date, Double)], asPace: Bool) -> [ChartSample] {
        let moving = speeds.filter { $0.1 > 0.5 }
        guard let start = moving.first?.0, let end = moving.last?.0, end > start else { return [] }
        let sliceCount = 48
        let sliceLength = end.timeIntervalSince(start) / Double(sliceCount)
        var sums = [Double](repeating: 0, count: sliceCount)
        var counts = [Int](repeating: 0, count: sliceCount)
        for (date, speed) in moving {
            let index = min(Int(date.timeIntervalSince(start) / sliceLength), sliceCount - 1)
            sums[index] += speed
            counts[index] += 1
        }
        var averages: [(offset: TimeInterval, speed: Double)] = []
        for index in 0..<sliceCount where counts[index] > 0 {
            let offset: TimeInterval = (Double(index) + 0.5) * sliceLength
            let speed: Double = sums[index] / Double(counts[index])
            averages.append((offset, speed))
        }
        guard averages.count > 2 else { return [] }
        let sortedSpeeds: [Double] = averages.map(\.speed).sorted()
        let lastIndex = Double(sortedSpeeds.count - 1)
        let low: Double = sortedSpeeds[Int(lastIndex * 0.05)]
        let high: Double = sortedSpeeds[Int(lastIndex * 0.95)]
        var samples: [ChartSample] = []
        for (index, average) in averages.enumerated() {
            let speed: Double = min(max(average.speed, low), high)
            // seconds per kilometre; the unit doesn't matter as the chart has no axes
            let value: Double = asPace ? -1000 / speed : speed
            samples.append(ChartSample(id: index, offset: average.offset, value: value))
        }
        return samples
    }
}

// MARK: - Shared views

/// The route drawn as a line in the rect it is given; use it with `aspectRatio(_:contentMode:)` to keep the route's proportions.
struct RouteShape: Shape {

    let points: [CGPoint]

    func path(in rect: CGRect) -> Path {
        Path { path in
            guard let first = points.first else { return }
            path.move(to: CGPoint(x: rect.minX + first.x * rect.width, y: rect.minY + first.y * rect.height))
            for point in points.dropFirst() {
                path.addLine(to: CGPoint(x: rect.minX + point.x * rect.width, y: rect.minY + point.y * rect.height))
            }
        }
    }
}

/// A chart without axes showing how the pace or speed developed during the workout, higher meaning faster.
struct WorkoutShareChart: View {

    let samples: [WorkoutShareContent.ChartSample]
    let color: Color

    var body: some View {
        if let domains = Self.domains(of: samples) {
            let baseline: Double = domains.y.lowerBound
            let fill = LinearGradient(colors: [color.opacity(0.7), color.opacity(0.05)], startPoint: .top, endPoint: .bottom)
            Chart(samples) { (sample: WorkoutShareContent.ChartSample) in
                AreaMark(
                    x: .value("time", sample.offset),
                    yStart: .value("baseline", baseline),
                    yEnd: .value("value", sample.value)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(fill)
                LineMark(
                    x: .value("time", sample.offset),
                    y: .value("value", sample.value)
                )
                .interpolationMethod(.catmullRom)
                .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                .foregroundStyle(color)
            }
            .chartXAxis(.hidden)
            .chartYAxis(.hidden)
            .chartLegend(.hidden)
            .chartYScale(domain: domains.y)
            .chartXScale(domain: domains.x)
        }
    }
    
    /// The time and value ranges of the chart, with a little room below the lowest value; `nil` if there is nothing to show.
    private static func domains(of samples: [WorkoutShareContent.ChartSample]) -> (x: ClosedRange<Double>, y: ClosedRange<Double>)? {
        let values: [Double] = samples.map(\.value)
        guard let minimum: Double = values.min(), let maximum: Double = values.max(), maximum > minimum else { return nil }
        let padding: Double = (maximum - minimum) * 0.1
        let firstOffset: Double = samples.first?.offset ?? 0
        let lastOffset: Double = samples.last?.offset ?? 1
        // the samples sit in the middle of their time slices, so the full time span reaches half a slice past the last one
        let end: Double = max(lastOffset + firstOffset, 1)
        return (x: 0...end, y: (minimum - padding)...maximum)
    }
}

/// A figure with a small caption above it, as shown on the shareable images.
struct WorkoutShareFigure: View {

    let label: String
    let value: WorkoutMetric.ValueRepresentation?
    var suffix: String? = nil
    var valueFont: Font = .system(size: 20, weight: .bold, design: .rounded)

    var body: some View {
        if let value {
            VStack(alignment: .leading, spacing: 1) {
                Text(label.uppercased())
                    .font(.system(size: 9, weight: .semibold))
                    .kerning(0.6)
                    .foregroundStyle(.white.opacity(0.7))
                    .lineLimit(1)
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    WorkoutMetricText(metricValue: value)
                        .font(valueFont)
                    if let suffix {
                        Text(suffix)
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.8))
                    }
                }
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .foregroundStyle(.white)
            }
        }
    }
}

/// The small joe's workout app mark on the shareable images.
struct WorkoutShareWordmark: View {

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: "figure.run")
            Text(verbatim: "joe's workout app")
        }
        .font(.system(size: 11, weight: .heavy, design: .rounded))
        .italic()
        .foregroundStyle(.white.opacity(0.9))
    }
}

/// The sport and the date of the workout on the shareable images.
struct WorkoutShareTitle: View {

    let content: WorkoutShareContent

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(content.type.description)
                .font(.system(size: 15, weight: .bold, design: .rounded))
            Text(content.startDate, format: .dateTime.weekday(.wide).day().month(.wide).year())
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.white.opacity(0.75))
        }
        .foregroundStyle(.white)
        .lineLimit(1)
    }
}
