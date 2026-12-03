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
import TFRouting

/// A button floating in the lower right corner of the main tabs, which opens the recording scene to start a workout or shows the
/// duration of the workout in progress.
struct RecordingBubble: View {
    
    /// The height of the bubble including its padding, which scrollable content should leave free at its end.
    nonisolated static let reservedHeight: CGFloat = size + 2 * Spacing.regular.rawValue
    private nonisolated static let size: CGFloat = 60
    
    @Environment(WorkoutRecorder.self) private var recorder
    @Environment(Router.self) private var router
    
    private var duration: WorkoutMetric.ValueRepresentation {
        switch recorder.duration {
        case .constant(let timeInterval): .duration(timeInterval)
        case .increasing(let startDate, let offset): .increasingDuration(startDate, offset)
        }
    }
    
    private var accessibilityLabelKey: LocalizedStringKey {
        if recorder.status.isCollectingData {
            "recording_bubble_in_progress"
        } else {
            "record_workout_action"
        }
    }
    
    var body: some View {
        Button(action: showRecordingScene) {
            if recorder.status.isCollectingData {
                HStack(spacing: .small) {
                    Image(systemName: "record.circle")
                    WorkoutMetricText(metricValue: duration)
                        .monospacedDigit()
                }
                .font(.headline)
                .foregroundStyle(.white)
                .padding(.horizontal, .regular)
                .frame(height: Self.size)
                .background(.red, in: .capsule)
            } else {
                Image(systemName: "figure.run")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .frame(width: Self.size, height: Self.size)
                    .background(.tint, in: .circle)
            }
        }
        .buttonStyle(.plain)
        .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
        .accessibilityLabel(Text(accessibilityLabelKey))
        .padding(.regular)
        .animation(.default, value: recorder.status.isCollectingData)
    }
    
    private func showRecordingScene() {
        router.route(RecordingRoute())
    }
}

extension View {
    
    /// Shows the ``RecordingBubble`` in the lower right corner and keeps the end of scrollable content clear of it.
    @MainActor
    func recordingBubble() -> some View {
        self
            .contentMargins(.bottom, RecordingBubble.reservedHeight, for: .scrollContent)
            .overlay(alignment: .bottomTrailing) {
                RecordingBubble()
            }
    }
}
