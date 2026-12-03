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


import JoesWorkoutAppCore
import SwiftUI

/// Summarises the workouts visible on the routes map with their distance per sport.
///
/// Dragging a finger across the card browses through the workouts from oldest to newest, which highlights the current one. The card
/// can also be expanded into a list of the individual workouts.
struct RoutesMapSummaryCard: View {

    /// The workouts in view, oldest first.
    let workouts: [WorkoutRouteOverview]
    @Binding var isExpanded: Bool
    /// The workout the finger is currently on while browsing.
    @Binding var scrubbedID: WorkoutRouteOverview.ID?
    /// Called when a workout in the expanded list is tapped.
    let select: @MainActor (WorkoutRouteOverview.ID) -> Void

    @State private var scrubAreaWidth: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            if isExpanded {
                SportDistanceList(totals: totals)
                Divider()
                workoutList
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    SportDistanceList(totals: totals)
                    scrubStrip
                }
                .contentShape(Rectangle())
                .onGeometryChange(for: CGFloat.self) { proxy in proxy.size.width } action: { scrubAreaWidth = $0 }
                .gesture(scrubGesture)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 20))
        .shadow(color: .black.opacity(0.2), radius: 12, y: 4)
        .sensoryFeedback(.selection, trigger: scrubbedID) { _, newValue in newValue != nil }
    }

    private var header: some View {
        HStack(spacing: 8) {
            Text("routes_map_summary_title")
                .font(.headline)
            Text(workouts.count, format: .number)
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 6)
                .background(.quaternary, in: .capsule)
            Spacer()
            Button {
                withAnimation(.snappy) {
                    isExpanded.toggle()
                }
            } label: {
                Image(systemName: "chevron.up")
                    .font(.subheadline.weight(.semibold))
                    .rotationEffect(.degrees(isExpanded ? 180 : 0))
                    .frame(width: 32, height: 32)
                    .background(.quaternary, in: .circle)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isExpanded ? Text("routes_map_summary_hide_workouts") : Text("routes_map_summary_show_workouts"))
        }
    }

    private var totals: [SportDistance] {
        var totals: [WorkoutType: (distance: Double, count: Int)] = [:]
        for workout in workouts {
            totals[workout.type, default: (0, 0)].distance += workout.distance
            totals[workout.type, default: (0, 0)].count += 1
        }
        return totals
            .map { SportDistance(type: $0.key, distance: $0.value.distance, workoutCount: $0.value.count) }
            .sorted { $0.distance > $1.distance }
    }

    // MARK: Browsing

    /// One mark per workout in the colour of its sport, oldest on the left, with the browsed workout raised.
    private var scrubStrip: some View {
        VStack(spacing: 4) {
            Canvas { context, size in
                let count = workouts.count
                guard count > 0 else { return }
                let slot = size.width / CGFloat(count)
                let gap = min(2, slot * 0.3)
                for (index, workout) in workouts.enumerated() {
                    let isScrubbed = workout.id == scrubbedID
                    let height = isScrubbed ? size.height : size.height * 0.55
                    let rect = CGRect(
                        x: CGFloat(index) * slot + gap / 2,
                        y: (size.height - height) / 2,
                        width: max(slot - gap, 1),
                        height: height
                    )
                    let opacity = scrubbedID == nil || isScrubbed ? 1 : 0.3
                    context.fill(
                        Path(roundedRect: rect, cornerRadius: min(rect.width / 2, 3)),
                        with: .color(workout.type.color.opacity(opacity))
                    )
                }
            }
            .frame(height: 24)
            .accessibilityHidden(true)
            HStack {
                if let first = workouts.first {
                    Text(first.startDate, format: .dateTime.day().month(.abbreviated).year())
                }
                Spacer()
                if workouts.count > 1, let last = workouts.last {
                    Text(last.startDate, format: .dateTime.day().month(.abbreviated).year())
                }
            }
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
    }

    private var scrubGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                guard !workouts.isEmpty, scrubAreaWidth > 0 else { return }
                let fraction = min(max(value.location.x / scrubAreaWidth, 0), 0.9999)
                let id = workouts[Int(fraction * CGFloat(workouts.count))].id
                if id != scrubbedID {
                    scrubbedID = id
                }
            }
            .onEnded { _ in
                scrubbedID = nil
            }
    }

    // MARK: List

    private var workoutList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(workouts.reversed()) { workout in
                    Button {
                        select(workout.id)
                    } label: {
                        WorkoutRouteRow(workout: workout)
                    }
                    .buttonStyle(.plain)
                    if workout.id != workouts.first?.id {
                        Divider()
                    }
                }
            }
        }
        .frame(maxHeight: 280)
        .scrollBounceBehavior(.basedOnSize)
    }
}

/// A row with the core details of a workout in the list of workouts in view.
private struct WorkoutRouteRow: View {

    let workout: WorkoutRouteOverview

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .foregroundStyle(workout.type.color)
                .frame(width: 10, height: 10)
            VStack(alignment: .leading, spacing: 2) {
                Text(workout.type.description)
                    .fontWeight(.medium)
                    .lineLimit(1)
                Text(workout.startDate, format: .dateTime.weekday(.abbreviated).day().month(.abbreviated).year())
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                WorkoutMetricText(metricValue: .longDistanceMeasurement(.init(value: workout.distance, unit: .meters)))
                    .fontWeight(.medium)
                WorkoutMetricText(metricValue: .duration(workout.activeDuration))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .monospacedDigit()
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }
}

/// A small bubble with the core details of a workout, shown above its route while browsing the workouts in view.
struct WorkoutRouteCallout: View {

    let workout: WorkoutRouteOverview

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Circle()
                    .foregroundStyle(workout.type.color)
                    .frame(width: 8, height: 8)
                Text(workout.type.description)
                    .font(.caption.weight(.semibold))
            }
            Text(workout.startDate, format: .dateTime.day().month(.abbreviated).year().hour().minute())
                .font(.caption2)
                .foregroundStyle(.secondary)
            HStack(spacing: 8) {
                WorkoutMetricText(metricValue: .longDistanceMeasurement(.init(value: workout.distance, unit: .meters)))
                WorkoutMetricText(metricValue: .duration(workout.activeDuration))
            }
            .font(.caption.weight(.medium))
            .monospacedDigit()
        }
        .lineLimit(1)
        .fixedSize()
        .padding(8)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(workout.type.color, lineWidth: 1.5))
        .shadow(color: .black.opacity(0.2), radius: 6, y: 2)
        .padding(.bottom, 8)
    }
}
