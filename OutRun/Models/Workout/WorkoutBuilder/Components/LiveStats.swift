//
//  LiveStats.swift
//
//  OutRun
//  Copyright (C) 2020 Tim Fraedrich <timfraedrich@icloud.com>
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
import CombineExt
import CoreLocation

class LiveStats: WorkoutBuilderComponent {
    
    // MARK: - Dataflow
    
    /// An Array of cancellables for binding to the workout builder.
    private var cancellables: [AnyCancellable] = []
    
    /// The relay to publish the current status of the `WorkoutBuilder`.
    fileprivate let statusRelay = CurrentValueRelay<WorkoutBuilder.Status>(.waiting)
    /// The relay to publish the type of workout the `WorkoutBuilder` is supposed to record.
    fileprivate let workoutTypeRelay = CurrentValueRelay<Workout.WorkoutType?>(nil)
    /// The relay to publish the distance shared by components.
    fileprivate let distanceRelay = CurrentValueRelay<String>(StatsHelper.string(for: 0, unit: UserPreferences.distanceMeasurementType.safeValue))
    /// The relay to publish the steps counted by components.
    fileprivate let stepsRelay = CurrentValueRelay<String>(StatsHelper.string(for: 0, unit: UnitCount.count))
    /// The relay to publish the current location regardless of whether it was recorded or not.
    fileprivate let currentLocationRelay = CurrentValueRelay<TempWorkoutRouteDataSample?>(nil)
    /// The relay to publish the recorded locations received from components.
    fileprivate let locationsRelay = CurrentValueRelay<[TempWorkoutRouteDataSample]>([])
    /// The relay to publish the heart rate samples received from components.
    fileprivate let currentHeartRateRelay = CurrentValueRelay<TempWorkoutHeartRateDataSample?>(nil)
    /// The relay to publish a components report of isufficient permissions to record the workout.
    fileprivate let insufficientPermissionRelay = PassthroughRelay<String>()
    
    /// The relay to publish a string describing the elapsed duration of the workout.
    fileprivate let durationRelay = CurrentValueRelay<String>(StatsHelper.string(for: 0, unit: UnitDuration.seconds, type: .clock))
    /// The relay to publish the energy burned during the workout as computed periodically.
    fileprivate let burnedEnergyRelay = CurrentValueRelay<String>(StatsHelper.string(for: 0, unit: UserPreferences.energyMeasurementType.safeValue))
    /// The relay to publish the speed returned in meters per second.
    fileprivate let speedRelay = CurrentValueRelay<String>(StatsHelper.string(for: 0, unit: UserPreferences.speedMeasurementType.safeValue, type: (UserPreferences.speedMeasurementType.safeValue == UnitSpeed.minutesPerLengthUnit(from: UnitLength.standardBigLocalUnit as! UnitLength)) ? .pace : .auto))
    
    // MARK: Binders
    
    /// Maps distance updates to a desired output.
    private var distanceMapper: (Double) -> String = { distance in
        return StatsHelper.string(for: distance, unit: UnitLength.standardUnit)
    }
    
    /// Maps distance updates to a desired output.
    private var stepsMapper: (Int?) -> String = { steps in
        return StatsHelper.string(for: Double(steps), unit: UnitCount.count)
    }
    
    /// Maps to duration output.
    private var durationMapper: (Date, Date?, [TempWorkoutPause], Date?) -> String? = { _, startDate, pauses, endDate in
        guard let startDate = startDate else { return nil }
        let duration = startDate.distance(to: endDate ?? Date()) - pauses.map { $0.duration }.reduce(0, +)
        return StatsHelper.string(for: duration, unit: UnitDuration.seconds, type: .clock)
    }
    
    /// Maps to burned energy output.
    private var burnedEnergyMapper: (Date, Workout.WorkoutType, Double) -> String? = { _, workoutType, distance in
        guard let weight = UserPreferences.weight.value else { return nil }
        let burnedEnergy = Computation.calculateBurnedEnergy(for: workoutType, distance: distance, weight: weight)
        return StatsHelper.string(for: burnedEnergy, unit: UnitEnergy.standardUnit)
    }
    
    /// Binds location updates and the current start date to this component for speed calculation
    private var speedMapper: ([TempWorkoutRouteDataSample], Date?, [TempWorkoutPause], Double) -> String? = { locations, startDate, pauses, distance in
        guard let startDate = startDate else { return nil }
        
        let speed: Double?
        
        if UserPreferences.displayRollingSpeed.value { // rolling
            
            var (tempDistance, tempDuration, lastLocation): (Double, Double, CLLocation?) = (0, 0, nil)
            
            for location in locations.reversed() where tempDistance < 1000 {
                guard !pauses.contains(where: { $0.contains(location.timestamp) }) else {
                    lastLocation = nil
                    continue
                }
                
                if let lastLocation = lastLocation {
                    tempDistance += location.clLocation.distance(from: lastLocation)
                    tempDuration += location.timestamp.distance(to: lastLocation.timestamp)
                }
                lastLocation = location.clLocation
            }
            
            guard tempDuration > 0, tempDistance > 0 else { return nil }
            speed = tempDistance / tempDuration
            
        } else { // average
            
            let duration = startDate.distance(to: Date()) - pauses.map { $0.duration }.reduce(0, +)
            guard duration > 0 else { return nil }
            speed = distance / duration
        }
        
        return StatsHelper.string(for: speed, unit: UnitSpeed.standardUnit)
    }
    
    // MARK: - Publishers
    
    var status: AnyPublisher<WorkoutBuilder.Status, Never> { self.statusRelay.eraseToAnyPublisher() }
    var workoutType: AnyPublisher<Workout.WorkoutType?, Never> { self.workoutTypeRelay.eraseToAnyPublisher() }
    var distance: AnyPublisher<String, Never> { self.distanceRelay.eraseToAnyPublisher() }
    var steps: AnyPublisher<String, Never> { self.stepsRelay.eraseToAnyPublisher() }
    var currentLocation: AnyPublisher<TempWorkoutRouteDataSample?, Never> { self.currentLocationRelay.eraseToAnyPublisher() }
    var locations: AnyPublisher<[TempWorkoutRouteDataSample], Never> { self.locationsRelay.eraseToAnyPublisher() }
    var currentHeartRate: AnyPublisher<TempWorkoutHeartRateDataSample?, Never> { self.currentHeartRateRelay.eraseToAnyPublisher() }
    var insufficientPermission: AnyPublisher<String, Never> { self.insufficientPermissionRelay.eraseToAnyPublisher() }
    var duration: AnyPublisher<String, Never> { self.durationRelay.eraseToAnyPublisher() }
    var burnedEnergy: AnyPublisher<String, Never> { self.burnedEnergyRelay.eraseToAnyPublisher() }
    var speed: AnyPublisher<String, Never> { self.speedRelay.eraseToAnyPublisher() }
    
    // MARK: WorkoutBuilderComponent
    
    public required init(builder: WorkoutBuilder) {
        self.bind(builder: builder)
    }
    
    func bind(builder: WorkoutBuilder) {
        
        self.cancellables = []
        let output = builder.tranform(Input())
            
        output.status.sink(receiveValue: statusRelay.accept).store(in: &cancellables)
        output.workoutType.sink(receiveValue: workoutTypeRelay.accept).store(in: &cancellables)
        output.distance.map(distanceMapper).sink(receiveValue: distanceRelay.accept).store(in: &cancellables)
        output.steps.map(stepsMapper).sink(receiveValue: stepsRelay.accept).store(in: &cancellables)
        output.currentLocation.sink(receiveValue: currentLocationRelay.accept).store(in: &cancellables)
        output.locations.sink(receiveValue: locationsRelay.accept).store(in: &cancellables)
        output.heartRates.map { $0.last }.sink(receiveValue: currentHeartRateRelay.accept).store(in: &cancellables)
        output.insufficientPermission.sink(receiveValue: insufficientPermissionRelay.accept).store(in: &cancellables)
        
        // The derived values combine several outputs of the builder. These are kept as plain state instead of
        // using `combineLatest`, which did not reliably emit for publishers delivered on background queues.
        output.status.sink { [weak self] value in self?.updateState { $0.status = value } }.store(in: &cancellables)
        output.workoutType.sink { [weak self] value in self?.updateState { $0.workoutType = value } }.store(in: &cancellables)
        output.startDate.sink { [weak self] value in self?.updateState { $0.startDate = value } }.store(in: &cancellables)
        output.endDate.sink { [weak self] value in self?.updateState { $0.endDate = value } }.store(in: &cancellables)
        output.pauses.sink { [weak self] value in self?.updateState { $0.pauses = value } }.store(in: &cancellables)
        output.distance.sink { [weak self] value in self?.updateState { $0.distance = value } }.store(in: &cancellables)
        output.locations.sink { [weak self] value in
            self?.updateState { $0.locations = value }
            self?.publishSpeed()
        }.store(in: &cancellables)
        
        Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.publishPeriodicValues() }
            .store(in: &cancellables)
    }
    
    // MARK: - State
    
    /// The latest values of the builder needed to compute derived statistics.
    private struct State {
        var status: WorkoutBuilder.Status = .waiting
        var workoutType: Workout.WorkoutType?
        var startDate: Date?
        var endDate: Date?
        var pauses: [TempWorkoutPause] = []
        var distance: Double = 0
        var locations: [TempWorkoutRouteDataSample] = []
    }
    
    private var state = State()
    private let stateLock = NSLock()
    
    private func updateState(_ update: (inout State) -> Void) {
        stateLock.lock()
        update(&state)
        stateLock.unlock()
        publishPeriodicValues()
    }
    
    private var currentState: State {
        stateLock.lock()
        defer { stateLock.unlock() }
        return state
    }
    
    private func publishSpeed() {
        let state = currentState
        if let speed = speedMapper(state.locations, state.startDate, state.pauses, state.distance) {
            speedRelay.accept(speed)
        }
    }
    
    /// Publishes the values depending on the current time.
    private func publishPeriodicValues() {
        // the average speed changes over time, and the rolling speed needs the start date which may arrive after the locations
        publishSpeed()
        let state = currentState
        // the current pause is only subtracted once it ended, so the duration is frozen while paused
        if !state.status.isPausedStatus, let duration = durationMapper(Date(), state.startDate, state.pauses, state.endDate) {
            durationRelay.accept(duration)
        }
        if let workoutType = state.workoutType, let energy = burnedEnergyMapper(Date(), workoutType, state.distance) {
            burnedEnergyRelay.accept(energy)
        }
    }
}
