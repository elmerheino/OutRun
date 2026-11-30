//
//  AutoPauseDetection.swift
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

/// A `WorkoutBuilderComponent` for detecting automatic pauses during a workout
public class AutoPauseDetection: WorkoutBuilderComponent {
    
    /// The current status of the bound workout builder.
    private var currentStatus: WorkoutBuilder.Status = .waiting
    /// The current predicted start date for an automatic pause.
    private var currentPredictedStartDate: Date?
    /// The type of workout being recorded.
    private var workoutType: Workout.WorkoutType = .unknown
    /// The timestamp of the first location of an uninterrupted series of locations below the pause speed threshold.
    private var slowSince: Date?
    
    /// The speed in meters per second below which the user is considered to be standing still.
    static let pauseSpeedThreshold: Double = 0.25
    /// The speed in meters per second above which an automatic pause is ended.
    static let resumeSpeedThreshold: Double = 0.5
    /// How long the user needs to stand still before the workout is paused automatically.
    static let pauseDelay: TimeInterval = 5
    
    // MARK: - Dataflow
    
    /// An Array of cancellables for binding to the workout builder.
    private var cancellables: [AnyCancellable] = []
    
    /// The relay to suggest a new status to the `WorkoutBuilder`.
    private let statusSuggestionRelay = PassthroughRelay<WorkoutBuilder.Status>()
    
    // MARK: Binders
    
    /// Binds status updates to this component.
    private var statusBinder: (WorkoutBuilder.Status) -> Void {
        return { [weak self] newStatus in
            guard let self else { return }
            self.currentStatus = newStatus
            if newStatus == .recording {
                self.currentPredictedStartDate = nil
                self.slowSince = nil
            }
        }
    }
    
    /// Binds location updates together with latest status to this component.
    private var updateBinder: (TempWorkoutRouteDataSample) -> Void {
        return { [weak self] location in
            guard let self else { return }
            let workoutType = self.workoutType
            guard !(self.currentStatus == .paused), self.currentStatus.isActiveStatus, location.speed >= 0, ![.walking, .hiking].contains(workoutType) else { return }
            
            // looking for end date
            ifStatement: if self.currentPredictedStartDate != nil {
                guard location.speed >= AutoPauseDetection.resumeSpeedThreshold else { break ifStatement }
                self.statusSuggestionRelay.accept(.recording)
                
            // looking for start date
            } else {
                guard location.speed <= AutoPauseDetection.pauseSpeedThreshold else {
                    self.slowSince = nil
                    break ifStatement
                }
                // a single slow location (e.g. right after starting or at a crossing) should not pause the workout
                let slowSince = self.slowSince ?? location.timestamp
                self.slowSince = slowSince
                guard slowSince.distance(to: location.timestamp) >= AutoPauseDetection.pauseDelay else { break ifStatement }
                self.currentPredictedStartDate = slowSince
                self.statusSuggestionRelay.accept(.autoPaused)
            }
        }
    }
    
    /// Binds a reset event to this component.
    private var resetBinder: (ORWorkoutInterface?) -> Void {
        return { [weak self] snapshot in
            guard let self else { return }
            self.currentPredictedStartDate = snapshot?.endDate
        }
    }
    
    // MARK: WorkoutBuilderComponent
    
    public required init(builder: WorkoutBuilder) {
        self.bind(builder: builder)
    }
    
    public func bind(builder: WorkoutBuilder) {
        
        let input = Input(statusSuggestion: statusSuggestionRelay.asBackgroundPublisher())
        let output = builder.tranform(input)
        
        output.status.sink(receiveValue: statusBinder).store(in: &cancellables)
        output.onReset.sink(receiveValue: resetBinder).store(in: &cancellables)
        
        output.workoutType.sink { [weak self] in self?.workoutType = $0 }.store(in: &cancellables)
        output.currentLocation
            .compactMap { $0 }
            .sink(receiveValue: updateBinder)
            .store(in: &cancellables)
    }
}
