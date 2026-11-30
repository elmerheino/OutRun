//
//  NewWorkoutViewModel.swift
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

import Foundation
import Combine
import CoreLocation
import MapKit

/// The view model of the `NewWorkoutView`, owning the `WorkoutBuilder` and its components while a workout is recorded.
final class NewWorkoutViewModel: ObservableObject {

    @Published private(set) var status: WorkoutBuilder.Status = .waiting
    @Published private(set) var workoutType: Workout.WorkoutType
    @Published private(set) var distance: String = "--"
    @Published private(set) var duration: String = "--"
    @Published private(set) var speed: String = "--"
    @Published private(set) var burnedEnergy: String = "--"
    @Published private(set) var steps: String = "--"
    /// The recorded route as map overlay.
    @Published private(set) var routeOverlays: [MKOverlay] = []

    /// A message explaining missing permissions required for recording.
    @Published var insufficientPermissionMessage: String?
    /// The handler of a just finished workout, awaiting a decision by the user.
    @Published var completionHandler: WorkoutCompletionActionHandler?
    /// A message informing the user about the outcome of saving or continuing a workout.
    @Published var resultMessage: String?

    var isRecording: Bool { status.isActiveStatus }
    var speedTitle: String {
        let unit = UserPreferences.speedMeasurementType.safeValue
        let isPace = [UnitSpeed.minutesPerLengthUnit(from: .kilometers), UnitSpeed.minutesPerLengthUnit(from: .miles)].contains(unit)
        if UserPreferences.displayRollingSpeed.value {
            return isPace ? LS["Workout.RollingPace"] : LS["Workout.CurrentSpeed"]
        }
        return isPace ? LS["Workout.TotalPace"] : LS["Workout.AverageSpeed"]
    }

    private let builder: WorkoutBuilder
    private let components: [WorkoutBuilderComponent]
    private let liveStats: LiveStats
    private var cancellables: [AnyCancellable] = []

    init(workoutType: Workout.WorkoutType? = nil) {
        let builder = WorkoutBuilder(workoutType: workoutType)
        let liveStats = LiveStats(builder: builder)
        self.builder = builder
        self.liveStats = liveStats
        self.workoutType = builder.workoutType
        self.components = [
            LocationManagement(builder: builder),
            AltitudeManagement(builder: builder),
            StepCounter(builder: builder),
            AutoPauseDetection(builder: builder),
            liveStats
        ]
        bind()
    }

    private func bind() {
        liveStats.status.receive(on: DispatchQueue.main).sink { [weak self] in self?.status = $0 }.store(in: &cancellables)
        liveStats.workoutType.compactMap { $0 }.receive(on: DispatchQueue.main).sink { [weak self] in self?.workoutType = $0 }.store(in: &cancellables)
        liveStats.distance.receive(on: DispatchQueue.main).sink { [weak self] in self?.distance = $0 }.store(in: &cancellables)
        liveStats.duration.receive(on: DispatchQueue.main).sink { [weak self] in self?.duration = $0 }.store(in: &cancellables)
        liveStats.speed.receive(on: DispatchQueue.main).sink { [weak self] in self?.speed = $0 }.store(in: &cancellables)
        liveStats.burnedEnergy.receive(on: DispatchQueue.main).sink { [weak self] in self?.burnedEnergy = $0 }.store(in: &cancellables)
        liveStats.steps.receive(on: DispatchQueue.main).sink { [weak self] in self?.steps = $0 }.store(in: &cancellables)
        liveStats.locations
            .map { locations -> [MKOverlay] in
                guard locations.count > 1 else { return [] }
                let coordinates = locations.map { CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude) }
                return [MKPolyline(coordinates: coordinates, count: coordinates.count)]
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in self?.routeOverlays = $0 }
            .store(in: &cancellables)
        liveStats.insufficientPermission.receive(on: DispatchQueue.main).sink { [weak self] in self?.insufficientPermissionMessage = $0 }.store(in: &cancellables)
        builder.completion.sink { [weak self] in self?.completionHandler = $0 }.store(in: &cancellables)
    }

    // MARK: - Controls

    func selectWorkoutType(_ type: Workout.WorkoutType) {
        builder.setWorkoutType(type)
    }

    /// Performs the main action depending on the current status: start, pause or resume.
    func primaryAction() {
        switch status {
        case .ready:
            builder.start()
        case .recording:
            builder.pause()
        case .paused, .autoPaused:
            builder.resume()
        case .waiting:
            break
        }
    }

    func stop() {
        builder.stop()
    }

    // MARK: - Completion

    func saveWorkout(completion: @escaping (Bool) -> Void = { _ in }) {
        guard let handler = completionHandler else { return }
        completionHandler = nil
        handler.saveWorkout { [weak self] success in
            self?.resultMessage = success ? LS["NewWorkoutCompletion.Save.Success"] : LS["NewWorkoutCompletion.Save.Error"]
            completion(success)
        }
    }

    func continueWorkout() {
        guard let handler = completionHandler else { return }
        completionHandler = nil
        if !handler.continueWorkout() {
            resultMessage = LS["NewWorkoutCompletion.Continue.Error"]
        }
    }

    func discardWorkout() {
        guard let handler = completionHandler else { return }
        completionHandler = nil
        handler.discardWorkout()
    }
}
