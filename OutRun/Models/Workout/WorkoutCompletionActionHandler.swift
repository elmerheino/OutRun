//
//  WorkoutCompletionActionHandler.swift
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

class WorkoutCompletionActionHandler {
    
    /// A `TempWorkout` object to be saved, discarded or handed back to a `WorkoutBuilder` by this class
    private var snapshot: TempWorkout
    
    /// A weak reference to a `WorkoutBuilder` to continue the workout
    private weak var builder: WorkoutBuilder?
    
    /// If `true` the `WorkoutCompletionActionHandler` did already perform an action, so no additional action should be taken
    private var didPerformAction: Bool = false
    
    /**
     Initialises the `WorkoutCompletionActionHandler` with the needed snapshot of an `TempWorkout`
     - parameter snapshot: a `TempWorkout` object to be saved, discarded or continued
     */
    public init(snapshot: TempWorkout, builder: WorkoutBuilder) {
        
        self.snapshot = snapshot
        self.builder = builder
        
    }
    
    /**
     Saves the workout if no other action was already performed; if the user enabled it, the workout is also synchronised with Apple Health.
     - parameter completion: a closure performed on the main thread indicating whether the workout was saved
     */
    public func saveWorkout(completion: @escaping (Bool) -> Void = { _ in }) {
        
        guard !self.didPerformAction else {
            return
        }
        
        self.didPerformAction = true
        
        DataManager.saveWorkout(object: self.snapshot) { (success, error, workout) in
            if success, let workout = workout, UserPreferences.synchronizeWorkoutsWithAppleHealth.value {
                HealthStoreManager.saveHealthWorkout(for: workout) { error, _ in
                    if let error = error {
                        print("[WorkoutCompletionActionHandler] Failed to save workout to Apple Health:", error.debugDescription)
                    }
                }
            }
            completion(success)
        }
    }
    
    /**
     Continues the workout if no other action was already performed and the builder is still active
     - returns: whether the workout could be continued
     */
    @discardableResult
    public func continueWorkout() -> Bool {
        
        guard !self.didPerformAction, let builder = self.builder else {
            return false
        }
        
        self.didPerformAction = true
        builder.continueWorkout(from: self.snapshot)
        return true
    }
    
    /**
     Discards the workout if no other action was already performed
     */
    public func discardWorkout() {
        self.didPerformAction = true
    }
    
}
