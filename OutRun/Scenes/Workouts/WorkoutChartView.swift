//
//  WorkoutChartView.swift
//
//  OutRun
//  Copyright (C) 2026 Tim Fraedrich <timfraedrich@icloud.com> and contributors
//
//  This program is free software: you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation, either version 3 of the License, or
//  (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with this program.  If not, see <http://www.gnu.org/licenses/>.
//

import SwiftUI
import Charts

/// A line chart of a metric plotted over the duration of a workout; paused sections are drawn in gray.
struct WorkoutChartView: View {

    let data: WorkoutChartData
    var isFullscreen: Bool = false

    @State private var selectedPoint: WorkoutChartPoint?

    var body: some View {
        Chart(data.points) { point in
            LineMark(
                x: .value("Time", point.time / 60),
                y: .value(data.title, point.value),
                series: .value("Segment", point.segment)
            )
            .foregroundStyle(point.isPaused ? Color.gray : Color.accentColor)
            .lineStyle(StrokeStyle(lineWidth: isFullscreen ? 2 : 3, lineCap: .round, lineJoin: .round))
            .interpolationMethod(.monotone)

            if let selectedPoint, selectedPoint.id == point.id {
                RuleMark(x: .value("Time", point.time / 60))
                    .foregroundStyle(Color.secondary.opacity(0.5))
                PointMark(
                    x: .value("Time", point.time / 60),
                    y: .value(data.title, point.value)
                )
                .foregroundStyle(Color.accentColor)
                .annotation(position: .top) {
                    Text(Self.valueString(point.value) + " " + data.unitSymbol)
                        .font(.caption.bold())
                        .padding(4)
                        .background(Color.tertiaryBackground)
                        .cornerRadius(4)
                }
            }
        }
        .chartXAxis {
            AxisMarks { value in
                AxisGridLine()
                AxisValueLabel {
                    if let minutes = value.as(Double.self) {
                        Text(Self.timeString(minutes * 60))
                    }
                }
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading)
        }
        .chartYScale(domain: .automatic(includesZero: false))
        .chartOverlay { proxy in
            GeometryReader { geometry in
                Rectangle()
                    .fill(Color.clear)
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { gesture in
                                let originX = geometry[proxy.plotAreaFrame].origin.x
                                guard let minutes: Double = proxy.value(atX: gesture.location.x - originX) else { return }
                                selectedPoint = data.points.min { abs($0.time / 60 - minutes) < abs($1.time / 60 - minutes) }
                            }
                            .onEnded { _ in selectedPoint = nil }
                    )
            }
        }
    }

    private static func valueString(_ value: Double) -> String {
        CustomNumberFormatting.string(from: value, fractionDigits: 1) ?? "--"
    }

    private static func timeString(_ seconds: TimeInterval) -> String {
        let formatter = DateComponentsFormatter()
        formatter.unitsStyle = .positional
        formatter.allowedUnits = seconds >= 3600 ? [.hour, .minute] : [.minute, .second]
        formatter.zeroFormattingBehavior = .pad
        return formatter.string(from: seconds) ?? ""
    }
}

/// A card containing a `WorkoutChartView` which can be expanded to fullscreen.
struct WorkoutChartCard: View {

    let data: WorkoutChartData
    @State private var isShowingFullscreen = false

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.UI.Padding.small) {
            HStack {
                Text(data.title)
                    .font(.headline)
                Text("(\(data.unitSymbol))")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
                Button {
                    isShowingFullscreen = true
                } label: {
                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                }
                .accessibilityLabel(LS["WorkoutStats.Fullscreen"])
            }
            WorkoutChartView(data: data)
                .frame(height: 180)
        }
        .padding(Constants.UI.Padding.normal)
        .background(Color.secondaryBackground)
        .cornerRadius(Constants.UI.CornerRadius.normal)
        .fullScreenCover(isPresented: $isShowingFullscreen) {
            FullscreenChartView(data: data)
        }
    }
}

/// Displays a chart on the whole screen; it rotates with the device so it can be viewed in landscape.
struct FullscreenChartView: View {

    let data: WorkoutChartData
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            WorkoutChartView(data: data, isFullscreen: true)
                .padding(Constants.UI.Padding.normal)
                .navigationTitle(data.title + " (\(data.unitSymbol))")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(LS["Done"]) { dismiss() }
                    }
                }
        }
    }
}
