//
//  WorkoutActions.swift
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

/// Actions which can be performed on saved workouts from multiple places in the UI.
enum WorkoutActions {

    /**
     Deletes a workout from the database.
     - parameter workout: the workout to delete
     - parameter alsoFromAppleHealth: whether the workout should be removed from Apple Health as well, if it was saved there
     - parameter completion: a closure performed on the main thread, providing an error message if something went wrong
     */
    static func delete(_ workout: Workout, alsoFromAppleHealth: Bool, completion: ((_ errorMessage: String?) -> Void)? = nil) {
        let completion = safeClosure(from: { (message: String?) in completion?(message) })

        let deleteLocally = {
            DataManager.deleteObject(object: workout) { success, _ in
                completion(success ? nil : LS["WorkoutDeletion.Error.Message"])
            }
        }

        if alsoFromAppleHealth && workout.healthKitUUID != nil {
            HealthStoreManager.deleteHealthWorkout(for: workout) { error in
                deleteLocally()
                if error != nil {
                    completion(LS["WorkoutDeletion.Error.AppleHealth.Message"])
                }
            }
        } else {
            deleteLocally()
        }
    }

    /**
     Adds the workout to Apple Health or removes it if it was already saved there.
     - parameter workout: the workout to add or remove
     - parameter completion: a closure performed on the main thread, providing an error message if something went wrong
     */
    static func toggleAppleHealth(for workout: Workout, completion: @escaping (_ errorMessage: String?) -> Void) {
        let completion = safeClosure(from: completion)

        if workout.healthKitUUID == nil {
            HealthStoreManager.saveHealthWorkout(for: workout) { error, _ in
                completion(isSuccess(error) ? nil : LS["AppleHealth.Add.Error"])
            }
        } else {
            HealthStoreManager.deleteHealthWorkout(for: workout) { error in
                completion(isSuccess(error) ? nil : LS["AppleHealth.Remove.Error"])
            }
        }
    }
    
    /// Missing optional authorisation (e.g. for heart rate samples) still means the operation succeeded.
    private static func isSuccess(_ error: HealthStoreManager.HealthError?) -> Bool {
        guard let error else { return true }
        if case .optionalAuthorisationMissing = error { return true }
        return false
    }

    /**
     Exports the workout to the given format.
     - parameter workout: the workout to export
     - parameter type: the format to export to
     - parameter completion: a closure performed on the main thread providing the urls of the exported files, empty if the export failed
     */
    static func export(_ workout: Workout, as type: ExportManager.ExportTypes, completion: @escaping ([URL]) -> Void) {
        ExportManager.export(as: type, for: .someWorkouts([workout])) { success, urls in
            completion(success ? urls : [])
        }
    }
}
