//
//  NewWorkoutView.swift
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
import MapKit

/// The screen used to record a new workout, showing a live map and statistics.
struct NewWorkoutView: View {

    @StateObject private var viewModel: NewWorkoutViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var isConfirmingClose = false
    @State private var isConfirmingDiscard = false
    @State private var isShowingGPSInfo = false
    @State private var userTrackingMode: MKUserTrackingMode = .follow

    private let columns = [
        GridItem(.flexible(), alignment: .topLeading),
        GridItem(.flexible(), alignment: .topLeading)
    ]

    init(workoutType: Workout.WorkoutType? = nil) {
        _viewModel = StateObject(wrappedValue: NewWorkoutViewModel(workoutType: workoutType))
    }

    var body: some View {
        VStack(spacing: -Constants.UI.Padding.big) {
            ZStack(alignment: .top) {
                mapArea
                    .ignoresSafeArea()
                HStack(alignment: .top) {
                    statusPill
                    Spacer()
                    CloseButton {
                        if viewModel.isRecording {
                            isConfirmingClose = true
                        } else if viewModel.completionHandler != nil {
                            isConfirmingDiscard = true
                        } else {
                            dismiss()
                        }
                    }
                }
                .padding(Constants.UI.Padding.normal)
            }
            menu
        }
        .background(Color.background.ignoresSafeArea())
        .interactiveDismissDisabled(viewModel.isRecording || viewModel.completionHandler != nil)
        // keep the screen awake while recording, like a bike computer would
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        .alert(LS["NewWorkoutViewController.Cancel.Error.Recording.Title"], isPresented: $isConfirmingClose) {
            Button(LS["NewWorkoutViewController.Cancel.Error.Recording.Action.StopRecording"], role: .destructive) {
                viewModel.stop()
            }
            Button(LS["Continue"], role: .cancel) {}
        } message: {
            Text(LS["NewWorkoutViewController.Cancel.Error.Recording.Message"])
        }
        .alert(LS["NewWorkoutViewController.WaitingAlert.Title"], isPresented: $isShowingGPSInfo) {
            Button(LS["Okay"], role: .cancel) {}
        } message: {
            Text(LS["NewWorkoutViewController.WaitingAlert.Message"])
        }
        .alert(
            LS["Error"],
            isPresented: Binding(
                get: { viewModel.insufficientPermissionMessage != nil },
                set: { if !$0 { viewModel.insufficientPermissionMessage = nil } }
            ),
            presenting: viewModel.insufficientPermissionMessage
        ) { _ in
            Button(LS["Open"]) {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button(LS["Okay"], role: .cancel) {}
        } message: { message in
            Text(message)
        }
        .alert(
            LS["NewWorkoutCompletion.Title"],
            isPresented: Binding(
                get: { viewModel.resultMessage != nil },
                set: { if !$0 { viewModel.resultMessage = nil } }
            ),
            presenting: viewModel.resultMessage
        ) { _ in
            Button(LS["Okay"], role: .cancel) {}
        } message: { message in
            Text(message)
        }
        .alert(LS["NewWorkoutViewController.Discard.Title"], isPresented: $isConfirmingDiscard) {
            Button(LS["Discard"], role: .destructive) {
                viewModel.discardWorkout()
                dismiss()
            }
            Button(LS["NewWorkoutViewController.Discard.SaveInstead"], role: .cancel) {
                viewModel.saveWorkout { success in
                    if success { dismiss() }
                }
            }
        } message: {
            Text(LS["NewWorkoutViewController.Discard.Message"])
        }
    }

    // MARK: - Map

    @ViewBuilder
    private var mapArea: some View {
        if UserPreferences.shouldShowMap.value {
            MapView(
                showsUserLocation: .constant(true),
                userTrackingMode: $userTrackingMode,
                overlays: .constant(viewModel.routeOverlays)
            )
            .overlay(alignment: .bottomTrailing) {
                Button {
                    userTrackingMode = .follow
                } label: {
                    Image(systemName: "location.fill")
                        .padding(Constants.UI.Padding.small + 4)
                        .background(.regularMaterial)
                        .clipShape(Circle())
                }
                .accessibilityLabel(LS["NewWorkoutViewController.Recenter"])
                .padding(Constants.UI.Padding.normal)
                .padding(.bottom, Constants.UI.Padding.big)
            }
        } else {
            ZStack {
                Color.secondaryBackground
                Image(systemName: viewModel.workoutType.systemImageName)
                    .font(.system(size: 96))
                    .foregroundColor(.secondary.opacity(0.4))
            }
        }
    }

    private var statusPill: some View {
        Button {
            if viewModel.status == .waiting {
                isShowingGPSInfo = true
            }
        } label: {
            HStack(spacing: Constants.UI.Padding.small) {
                Circle()
                    .fill(Color(viewModel.status.color))
                    .frame(width: 10, height: 10)
                Text(viewModel.status.title)
                    .font(.subheadline.bold())
                    .foregroundColor(.primary)
                if viewModel.status == .waiting {
                    Image(systemName: "info.circle")
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, Constants.UI.Padding.normal)
            .padding(.vertical, Constants.UI.Padding.small)
            .background(.regularMaterial)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Menu

    private var menu: some View {
        MenuView {
            VStack(alignment: .leading, spacing: Constants.UI.Padding.normal) {
                WorkoutTypeSelector(
                    selection: viewModel.workoutType,
                    isEnabled: !viewModel.isRecording,
                    onSelect: viewModel.selectWorkoutType
                )

                MetricView(viewModel: MetricViewModel(title: LS["Workout.Duration"], value: viewModel.duration))

                LazyVGrid(columns: columns, alignment: .leading, spacing: Constants.UI.Padding.normal) {
                    MetricView(viewModel: MetricViewModel(title: LS["Workout.Distance"], value: viewModel.distance, size: .small))
                    MetricView(viewModel: MetricViewModel(title: viewModel.speedTitle, value: viewModel.speed, size: .small))
                    MetricView(viewModel: MetricViewModel(title: LS["Workout.BurnedCalories"], value: viewModel.burnedEnergy, size: .small))
                    MetricView(viewModel: MetricViewModel(title: LS["Workout.Steps"], value: viewModel.steps, size: .small))
                }

                if viewModel.completionHandler != nil {
                    completionControls
                } else {
                    controls
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var controls: some View {
        HStack(spacing: Constants.UI.Padding.normal) {
            if viewModel.isRecording {
                Button(action: viewModel.stop) {
                    Label(LS["Stop"], systemImage: "stop.fill")
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(Color.red)
                }
                .transition(.move(edge: .leading).combined(with: .opacity))
            }
            Button(action: viewModel.primaryAction) {
                Label(primaryActionTitle, systemImage: primaryActionImage)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(viewModel.status == .waiting ? Color.gray : Color.accentColor)
            }
            .disabled(viewModel.status == .waiting)
        }
        .font(.headline)
        .foregroundColor(.white)
        .buttonStyle(.plain)
        .cornerRadius(Constants.UI.CornerRadius.normal)
        .animation(.default, value: viewModel.isRecording)
    }

    /// Lets the user decide what to do with a just finished workout.
    private var completionControls: some View {
        VStack(alignment: .leading, spacing: Constants.UI.Padding.small) {
            Text(LS["NewWorkoutCompletion.Title"])
                .font(.headline)
            Text(LS["NewWorkoutViewController.Save.Message"])
                .font(.subheadline)
                .foregroundColor(.secondary)
            HStack(spacing: Constants.UI.Padding.small) {
                Button {
                    isConfirmingDiscard = true
                } label: {
                    Text(LS["Discard"])
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(Color.red)
                        .cornerRadius(Constants.UI.CornerRadius.normal)
                }
                Button(action: viewModel.continueWorkout) {
                    Text(LS["Continue"])
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(Color.gray)
                        .cornerRadius(Constants.UI.CornerRadius.normal)
                }
                Button {
                    viewModel.saveWorkout { success in
                        if success { dismiss() }
                    }
                } label: {
                    Text(LS["Save"])
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(Color.accentColor)
                        .cornerRadius(Constants.UI.CornerRadius.normal)
                }
            }
            .font(.headline)
            .foregroundColor(.white)
            .buttonStyle(.plain)
        }
    }
    
    private var primaryActionTitle: String {
        switch viewModel.status {
        case .waiting:
            return LS["WorkoutBuilder.Status.Waiting"]
        case .ready:
            return LS["Start"]
        case .recording:
            return LS["Pause"]
        case .paused, .autoPaused:
            return LS["Resume"]
        }
    }

    private var primaryActionImage: String {
        switch viewModel.status {
        case .waiting:
            return "location.slash"
        case .ready, .paused, .autoPaused:
            return "play.fill"
        case .recording:
            return "pause.fill"
        }
    }
}
