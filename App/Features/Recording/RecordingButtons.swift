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

import SwiftUI

struct RecordingButtons: View {
    
    private let isRecording: Bool
    private let isPaused: Bool
    private let startAction: () -> Void
    private let endAction: () -> Void
    private let pauseAction: () -> Void
    private let resumeAction: () -> Void
    private let addManuallyAction: (() -> Void)?
    private let scanRowingMonitorAction: (() -> Void)?
    private let logStrengthTrainingAction: (() -> Void)?
    
    var body: some View {
        HStack(spacing: .regular) {
            if isRecording {
                pauseResumeButton
            } else if let addManuallyAction, scanRowingMonitorAction != nil || logStrengthTrainingAction != nil {
                addManuallyMenu(addManually: addManuallyAction)
            } else if let addManuallyAction {
                ActionButton("recording_add_manually", systemImage: "square.and.pencil", prominent: false, maxWidth: nil, action: addManuallyAction)
            }
            startEndButton
        }
    }
    
    /// The ways to add a workout without recording it: filling in the form, logging the exercises of a gym workout, or reading a rowing
    /// machine's monitor from a photo.
    private func addManuallyMenu(addManually: @escaping () -> Void) -> some View {
        Menu {
            Button("recording_add_manually_form", systemImage: "square.and.pencil", action: addManually)
            if let logStrengthTrainingAction {
                Button("recording_add_strength_training", systemImage: "dumbbell", action: logStrengthTrainingAction)
            }
            if let scanRowingMonitorAction {
                Button("recording_add_from_rowing_monitor", systemImage: "text.viewfinder", action: scanRowingMonitorAction)
            }
        } label: {
            Label("recording_add_manually", systemImage: "square.and.pencil")
                .bold()
        }
        .buttonStyle(.action)
        .controlSize(.large)
    }

    @ViewBuilder private var startEndButton: some View {
        ActionButton(isRecording ? "recording_end_short" : "recording_start_short", action: startEndAction)
    }
    
    @ViewBuilder private var pauseResumeButton: some View {
        ActionButton(maxWidth: nil, action: pauseResumeAction) {
            Image(systemName: isPaused ? "play" : "pause").symbolVariant(.fill)
        }
        .tint(.gray)
    }
    
    init(
        isRecording: Bool,
        isPaused: Bool,
        startAction: @escaping () -> Void,
        endAction: @escaping () -> Void,
        pauseAction: @escaping () -> Void,
        resumeAction: @escaping () -> Void,
        addManuallyAction: (() -> Void)? = nil,
        scanRowingMonitorAction: (() -> Void)? = nil,
        logStrengthTrainingAction: (() -> Void)? = nil
    ) {
        self.isRecording = isRecording
        self.isPaused = isPaused
        self.startAction = startAction
        self.endAction = endAction
        self.pauseAction = pauseAction
        self.resumeAction = resumeAction
        self.addManuallyAction = addManuallyAction
        self.scanRowingMonitorAction = scanRowingMonitorAction
        self.logStrengthTrainingAction = logStrengthTrainingAction
    }
    
    private func startEndAction() {
        if isRecording {
            endAction()
        } else {
            startAction()
        }
    }
    
    private func pauseResumeAction() {
        if isPaused {
            resumeAction()
        } else {
            pauseAction()
        }
    }
}

#Preview {
    RecordingButtons(
        isRecording: true,
        isPaused: false,
        startAction: {},
        endAction: {},
        pauseAction: {},
        resumeAction: {}
    )
}
