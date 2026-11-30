//
//  AppDelegate.swift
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

import UIKit
import Foundation
import CoreStore
import HealthKit
import CoreLocation
import Combine

class AppDelegate: UIResponder, UIApplicationDelegate, ObservableObject {
    
    @Published var appLaunchState: AppLaunchState = .loading
    /// The progress of a running database migration between 0 and 1.
    @Published var migrationProgress: Double = 0
    
    static let lastVersion = UserPreference.Optional<String>(key: "lastVersion", initialValue: "1.0")
    
    private var migrationObservation: NSKeyValueObservation?
    private var cancellables: [AnyCancellable] = []

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        DataManager.setup(
            completion: { error in
                self.migrationObservation = nil
                
                if let error = error {
                    print("[AppDelegate] Failed to set up data management:", error)
                    self.appLaunchState = .failed
                    return
                }
                
                self.appLaunchState = .done
                AppDelegate.lastVersion.value = Config.version
                
                // the health observers need permissions granted during setup, so they are started once the app is set up
                UserPreferences.isSetUp.publisher
                    .removeDuplicates()
                    .filter { $0 }
                    .receive(on: DispatchQueue.main)
                    .sink { _ in HealthStoreManager.setupObservers() }
                    .store(in: &self.cancellables)

            }, migration: { progress in
                
                self.appLaunchState = .migration
                self.migrationObservation = progress.observe(\.fractionCompleted, options: [.initial, .new]) { progress, _ in
                    DispatchQueue.main.async {
                        self.migrationProgress = progress.fractionCompleted
                    }
                }
            }
        )
        
        return true
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        WorkoutMapImageManager.suspendRenderProcess()
        ApplicationStateObservation.stateChanged(to: .background)
    }

    func applicationWillEnterForeground(_ application: UIApplication) {
        WorkoutMapImageManager.resumeRenderProcess()
        ApplicationStateObservation.stateChanged(to: .foreground)
    }

    func applicationWillTerminate(_ application: UIApplication) {}
    
    enum AppLaunchState {
        case loading
        case migration
        case done
        case failed
    }
}
