//
//  WorkoutPersistenceTests.swift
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

import XCTest
import Combine
import CoreStore
@testable import OutRun

/// Tests saving a workout and reading it back the way the app's screens do.
final class WorkoutPersistenceTests: XCTestCase {

    private var savedWorkout: Workout?

    /// Whether the first, possibly very slow write to the database of a freshly booted simulator was done.
    private static var isDatabaseWarmedUp = false
    
    override func setUp() {
        super.setUp()
        // the test host (the app) sets up the database on launch
        waitUntil(timeout: 30) { DataManager.isSetUp }
        
        // on CI the very first write after launch has taken about a minute, while every later one was quick
        guard !WorkoutPersistenceTests.isDatabaseWarmedUp else { return }
        let warmedUp = expectation(description: "first write")
        DataManager.saveWorkout(object: makeWorkout()) { _, _, workout in
            guard let workout else { warmedUp.fulfill(); return }
            DataManager.deleteObject(object: workout) { _, _ in warmedUp.fulfill() }
        }
        wait(for: [warmedUp], timeout: 180)
        WorkoutPersistenceTests.isDatabaseWarmedUp = true
    }

    override func tearDown() {
        if let workout = savedWorkout {
            let deleted = expectation(description: "deleted")
            DataManager.deleteObject(object: workout) { _, _ in deleted.fulfill() }
            wait(for: [deleted], timeout: 10)
        }
        super.tearDown()
    }

    /// A workout of ten minutes with a route sample every 30 seconds and a manual pause from 200 to 260 seconds.
    private func makeWorkout() -> NewWorkout {
        let start = Date().addingTimeInterval(-3600).rounded()
        let route = (0..<20).map { index in
            TempWorkoutRouteDataSample(
                uuid: nil, timestamp: start.addingTimeInterval(Double(index) * 30),
                latitude: 60.17 + Double(index) * 0.0002, longitude: 24.94, altitude: 10 + Double(index),
                horizontalAccuracy: 5, verticalAccuracy: 5, speed: 2 + Double(index) * 0.1, direction: 0
            )
        }
        let pause = TempWorkoutPause(uuid: nil, startDate: start.addingTimeInterval(200), endDate: start.addingTimeInterval(260), pauseType: .manual)
        return NewWorkout(
            workoutType: .crossCountrySkiing, distance: 1200, steps: nil,
            startDate: start, endDate: start.addingTimeInterval(600),
            isRace: false, comment: nil, isUserModified: false, finishedRecording: true,
            heartRates: [], routeData: route, pauses: [pause], workoutEvents: []
        )
    }

    private func save(_ newWorkout: NewWorkout, file: StaticString = #filePath, line: UInt = #line) -> Workout? {
        let saved = expectation(description: "saved")
        let start = Date()
        DataManager.saveWorkout(object: newWorkout) { success, error, workout in
            XCTAssertTrue(success, "saving failed: \(String(describing: error))", file: file, line: line)
            self.savedWorkout = workout
            saved.fulfill()
        }
        // the first write to a freshly created simulator can be slow on CI machines
        let result = XCTWaiter.wait(for: [saved], timeout: 60)
        if result != .completed {
            XCTFail("saving did not finish within 60 s; \(diagnoseStall())", file: file, line: line)
        }
        print("[WorkoutPersistenceTests] saving took \(Date().timeIntervalSince(start)) s")
        return savedWorkout
    }

    /// Tells apart a slow machine from a blocked database queue or main thread when saving does not finish.
    private func diagnoseStall() -> String {
        let mainResponds = expectation(description: "main queue responds")
        DispatchQueue.main.async { mainResponds.fulfill() }
        let mainResult = XCTWaiter.wait(for: [mainResponds], timeout: 10)
        
        let transactionRuns = expectation(description: "transaction runs")
        let transactionCompletes = expectation(description: "transaction completes")
        DataManager.dataStack.perform(asynchronous: { _ in transactionRuns.fulfill() }, completion: { _ in transactionCompletes.fulfill() })
        let transactionResult = XCTWaiter.wait(for: [transactionRuns, transactionCompletes], timeout: 20, enforceOrder: true)
        
        let lateSave = savedWorkout != nil
        return "main queue responds: \(mainResult == .completed), new transaction completes: \(transactionResult == .completed), original save completed late: \(lateSave)"
    }
    
    func testSavedWorkoutCanBeReadOffTheMainThread() throws {
        let workout = try XCTUnwrap(save(makeWorkout()))
        XCTAssertEqual(workout.workoutType, .crossCountrySkiing)

        // e.g. synchronising with Apple Health reads the saved workout on a background queue
        let read = expectation(description: "read in background")
        DispatchQueue.global().async {
            XCTAssertEqual(workout.routeData.count, 20)
            XCTAssertEqual(workout.pauses.count, 1)
            XCTAssertEqual(workout.heartRates.count, 0)
            XCTAssertEqual(workout.routeData.first?.latitude, 60.17)
            XCTAssertEqual(workout.asTemp.routeData.count, 20)
            read.fulfill()
        }
        wait(for: [read], timeout: 10)
    }

    func testChartSeriesAreSplitAtPausesWithPositiveTimestamps() throws {
        let workout = try XCTUnwrap(save(makeWorkout()))

        let queried = expectation(description: "queried")
        var series: WorkoutStatsSeries<Bool, Double, WorkoutRouteDataSample> = []
        DataManager.querySectionedMetrics(
            from: workout,
            samples: \Workout._routeData,
            metric: \WorkoutRouteDataSample._speed.value
        ) { result in
            series = result
            queried.fulfill()
        }
        wait(for: [queried], timeout: 10)

        // samples at 210 s and 240 s lie inside the pause
        XCTAssertEqual(series.sections.map { $0.sectionValue }, [false, true, false])
        XCTAssertEqual(series.sections.map { $0.data.count }, [7, 2, 11])
        let timestamps = series.sections.flatMap { $0.data.map { $0.timestamp } }
        XCTAssertEqual(timestamps.first, 0)
        XCTAssertEqual(timestamps.last, 570)
        XCTAssertEqual(timestamps, timestamps.sorted())
    }

    func testDetailScreenLoadsRouteChartsAndStats() throws {
        let workout = try XCTUnwrap(save(makeWorkout()))

        let viewModel = WorkoutDetailViewModel(workout: workout)
        waitUntil(timeout: 10) { viewModel.routeCoordinates.count == 20 && viewModel.charts.count == 2 && !viewModel.metricGroups.isEmpty }
        XCTAssertEqual(viewModel.charts.first?.points.count, 20)
        XCTAssertTrue(viewModel.metricGroups.flatMap { $0.metrics }.contains { $0.title == LS["WorkoutStats.TopSpeed"] })
    }
}

private extension Date {
    func rounded() -> Date {
        Date(timeIntervalSinceReferenceDate: timeIntervalSinceReferenceDate.rounded())
    }
}
