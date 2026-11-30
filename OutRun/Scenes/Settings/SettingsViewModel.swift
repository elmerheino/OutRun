//
//  SettingsViewModel.swift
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

/// The view model of the `SettingsView`, exposing user preferences as observable values.
final class SettingsViewModel: ObservableObject {

    // MARK: - User

    @Published var name: String {
        didSet { UserPreferences.name.value = name.isEmpty ? nil : name }
    }
    @Published var weightText: String

    var weightUnitSymbol: String { UserPreferences.weightMeasurementType.safeValue.symbol }

    // MARK: - Recording

    @Published var standardWorkoutType: Workout.WorkoutType {
        didSet { UserPreferences.standardWorkoutType.value = standardWorkoutType.rawValue }
    }
    @Published var shouldShowMap: Bool {
        didSet { UserPreferences.shouldShowMap.value = shouldShowMap }
    }
    @Published var gpsAccuracy: Double? {
        didSet { UserPreferences.gpsAccuracy.value = gpsAccuracy }
    }
    @Published var displayRollingSpeed: Bool {
        didSet { UserPreferences.displayRollingSpeed.value = displayRollingSpeed }
    }

    /// The selectable GPS accuracy filters; `nil` meaning the standard (automatic) behaviour, `-1` turning the filter off.
    let gpsAccuracyOptions: [(title: String, value: Double?)] = [
        (LS["Settings.GPSAccuracy.Standard"], nil),
        (LS["Settings.GPSAccuracy.High"] + " (20 m)", 20),
        (LS["Settings.GPSAccuracy.Acceptable"] + " (30 m)", 30),
        (LS["Settings.GPSAccuracy.LastResort"] + " (50 m)", 50),
        (LS["Settings.GPSAccuracy.Off"], -1)
    ]

    // MARK: - Apple Health

    @Published private(set) var synchronizeWorkouts: Bool
    @Published private(set) var synchronizeWeight: Bool
    @Published private(set) var automaticallyImportWorkouts: Bool

    // MARK: - State

    @Published private(set) var isBusy = false
    @Published var alertMessage: String?
    @Published var exportedFiles: [URL]?

    /// Incremented whenever unit preferences change so dependent views refresh.
    @Published private(set) var unitRevision = 0

    init() {
        self.name = UserPreferences.name.value ?? ""
        self.weightText = SettingsViewModel.formattedWeight()
        self.standardWorkoutType = Workout.WorkoutType(rawValue: UserPreferences.standardWorkoutType.value)
        self.shouldShowMap = UserPreferences.shouldShowMap.value
        self.gpsAccuracy = UserPreferences.gpsAccuracy.value
        self.displayRollingSpeed = UserPreferences.displayRollingSpeed.value
        self.synchronizeWorkouts = UserPreferences.synchronizeWorkoutsWithAppleHealth.value
        self.synchronizeWeight = UserPreferences.synchronizeWeightWithAppleHealth.value
        self.automaticallyImportWorkouts = UserPreferences.automaticallyImportNewHealthWorkouts.value
    }

    // MARK: - Weight

    private static func formattedWeight() -> String {
        guard let weight = UserPreferences.weight.value else { return "" }
        let value = UserPreferences.weightMeasurementType.convert(fromValue: weight, toPrefered: true)
        return CustomNumberFormatting.string(from: value, fractionDigits: 2) ?? ""
    }

    /// Validates and saves the entered weight, synchronising it with Apple Health if desired.
    func commitWeight() {
        guard let value = CustomNumberFormatting.number(from: weightText), value > 0 else {
            if weightText.trimmingCharacters(in: .whitespaces).isEmpty {
                UserPreferences.weight.value = nil
            }
            weightText = SettingsViewModel.formattedWeight()
            return
        }
        let weight = UserPreferences.weightMeasurementType.convert(fromValue: value, toPrefered: false)
        UserPreferences.weight.value = weight
        weightText = SettingsViewModel.formattedWeight()

        if UserPreferences.synchronizeWeightWithAppleHealth.value {
            HealthStoreManager.saveWeight(for: NSMeasurement(doubleValue: weight, unit: UnitMass.kilograms)) { error in
                if error != nil {
                    print("[SettingsViewModel] Failed to sync weight with Apple Health")
                }
            }
        }
    }

    // MARK: - Units

    func unitsDidChange() {
        weightText = SettingsViewModel.formattedWeight()
        unitRevision += 1
    }

    // MARK: - Apple Health

    func setSynchronizeWorkouts(_ isOn: Bool) {
        updateHealthPreference(UserPreferences.synchronizeWorkoutsWithAppleHealth, to: isOn) { [weak self] in
            self?.synchronizeWorkouts = $0
            if !$0 {
                UserPreferences.automaticallyImportNewHealthWorkouts.value = false
                self?.automaticallyImportWorkouts = false
            }
        }
    }

    func setSynchronizeWeight(_ isOn: Bool) {
        updateHealthPreference(UserPreferences.synchronizeWeightWithAppleHealth, to: isOn) { [weak self] in
            self?.synchronizeWeight = $0
        }
    }

    func setAutomaticallyImportWorkouts(_ isOn: Bool) {
        updateHealthPreference(UserPreferences.automaticallyImportNewHealthWorkouts, to: isOn) { [weak self] in
            self?.automaticallyImportWorkouts = $0
        }
    }

    private func updateHealthPreference(_ preference: UserPreference.Required<Bool>, to isOn: Bool, update: @escaping (Bool) -> Void) {
        guard isOn else {
            preference.value = false
            update(false)
            return
        }
        PermissionManager.standard.checkHealthPermission { success in
            DispatchQueue.main.async {
                preference.value = success
                update(success)
                if success {
                    HealthStoreManager.setupObservers()
                } else {
                    self.alertMessage = LS["Setup.Permission.AppleHealth.Error"]
                }
            }
        }
    }

    /// Imports all workouts from Apple Health which are not saved in the app yet.
    func importFromAppleHealth() {
        perform { finish in
            HealthStoreManager.queryUnsyncedHealthWorkouts { error, healthWorkouts in
                guard error == nil else {
                    finish(LS["ImportList.Error.FetchFailed.Message"])
                    return
                }
                guard !healthWorkouts.isEmpty else {
                    finish(LS["Settings.ImportFromAppleHealth.NothingToImport"])
                    return
                }
                DataManager.saveWorkouts(objects: healthWorkouts) { success, _, workouts in
                    finish(success ? String(format: LS["Settings.ImportFromAppleHealth.Success"], workouts.count) : LS["HKImport.ImportAll.Error"])
                }
            }
        }
    }

    /// Saves all workouts which are not yet saved in Apple Health there.
    func synchronizeAllWorkouts() {
        perform { finish in
            HealthStoreManager.saveAllWorkouts { error, allSavedAlready in
                if allSavedAlready {
                    finish(LS["Settings.SyncAll.AllSyncedAlready"])
                } else if error != nil {
                    finish(LS["Settings.SyncAll.Error"])
                } else {
                    finish(LS["Settings.SyncAll.Success"])
                }
            }
        }
    }

    // MARK: - Data

    func createBackup() {
        perform { finish in
            ExportManager.export(as: .orbup, for: .all) { [weak self] success, urls in
                if success, !urls.isEmpty {
                    self?.exportedFiles = urls
                    finish(nil)
                } else {
                    finish(LS["ExportManager.BackupError"])
                }
            }
        }
    }

    func importBackup(from url: URL) {
        perform { finish in
            let isSecurityScoped = url.startAccessingSecurityScopedResource()
            BackupManager.insertBackup(from: url) { success, _, _ in
                if isSecurityScoped {
                    url.stopAccessingSecurityScopedResource()
                }
                finish(success ? LS["Settings.ImportBackupData.Success"] : LS["Settings.ImportBackupData.Error"])
            }
        }
    }

    /**
     Deletes all data saved by the app and resets the app to the setup state.
     - parameter alsoFromAppleHealth: whether all objects saved to Apple Health by this app should be deleted too
     */
    func deleteAllData(alsoFromAppleHealth: Bool) {
        perform { finish in
            let deleteLocally = {
                DataManager.deleteAll { success, _ in
                    DispatchQueue.main.async {
                        guard success else {
                            finish(LS["Settings.DeleteAll.Error.Message"])
                            return
                        }
                        finish(nil)
                        UserPreferences.reset()
                        // resetting the preferences does not notify observers, so setup has to be triggered explicitly
                        UserPreferences.isSetUp.value = false
                    }
                }
            }
            if alsoFromAppleHealth {
                HealthStoreManager.deleteAllObjects { error in
                    if error != nil {
                        print("[SettingsViewModel] Failed to delete all objects from Apple Health")
                    }
                    deleteLocally()
                }
            } else {
                deleteLocally()
            }
        }
    }

    // MARK: - Helper

    /// Performs an asynchronous action while indicating activity; the action calls `finish` with an optional message for the user.
    private func perform(_ action: (_ finish: @escaping (String?) -> Void) -> Void) {
        guard !isBusy else { return }
        isBusy = true
        action { [weak self] message in
            DispatchQueue.main.async {
                self?.isBusy = false
                if let message {
                    self?.alertMessage = message
                }
            }
        }
    }
}
