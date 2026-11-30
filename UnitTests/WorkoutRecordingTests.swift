//
//  WorkoutRecordingTests.swift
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
@testable import OutRun

/// Tests recording a workout with a `WorkoutBuilder` without needing real location services.
final class WorkoutRecordingTests: XCTestCase {

    private var cancellables: [AnyCancellable] = []

    override func tearDown() {
        cancellables = []
        super.tearDown()
    }

    private func startRecording(_ builder: WorkoutBuilder, gps: FakeLocationComponent) {
        gps.becomeReady()
        waitUntil { builder.status == .ready }
        builder.start()
        waitUntil { builder.status == .recording }
    }

    func testDurationIncreasesWhileRecording() {
        let builder = WorkoutBuilder(workoutType: .running)
        let gps = FakeLocationComponent(builder: builder)
        let liveStats = LiveStats(builder: builder)
        let durations = Recorder<String>()
        liveStats.duration.sink(receiveValue: durations.append).store(in: &cancellables)

        startRecording(builder, gps: gps)
        spin(for: 3.5)

        let distinct = Set(durations.values)
        XCTAssertGreaterThanOrEqual(distinct.count, 3, "duration did not keep increasing: \(durations.values)")
        XCTAssertTrue(durations.values.contains { $0.hasSuffix(":02") || $0.hasSuffix(":03") }, "unexpected durations: \(durations.values)")
    }

    func testDurationIsFrozenWhilePausedAndContinuesAfterwards() {
        let builder = WorkoutBuilder(workoutType: .running)
        let gps = FakeLocationComponent(builder: builder)
        let liveStats = LiveStats(builder: builder)
        let durations = Recorder<String>()
        liveStats.duration.sink(receiveValue: durations.append).store(in: &cancellables)

        startRecording(builder, gps: gps)
        spin(for: 1.5)
        builder.pause()
        waitUntil { builder.status == .paused }
        let countWhenPaused = durations.values.count
        spin(for: 2.5)
        XCTAssertEqual(durations.values.count, countWhenPaused, "duration changed while paused: \(durations.values)")

        builder.resume()
        waitUntil { builder.status == .recording }
        spin(for: 2.5)
        XCTAssertGreaterThan(durations.values.count, countWhenPaused, "duration did not continue after resuming")
        // about 4 s were active; 6 s or more would mean the 2.5 s pause was counted as active time
        XCTAssertFalse(durations.values.contains { $0.hasSuffix(":06") || $0.hasSuffix(":07") || $0.hasSuffix(":08") }, "pause was counted as active time: \(durations.values)")
    }

    func testSpeedIsComputedFromRecordedLocations() {
        let builder = WorkoutBuilder(workoutType: .running)
        let gps = FakeLocationComponent(builder: builder)
        let liveStats = LiveStats(builder: builder)
        let speeds = Recorder<String>()
        liveStats.speed.sink(receiveValue: speeds.append).store(in: &cancellables)
        
        startRecording(builder, gps: gps)
        let initial = speeds.values.last
        let now = Date()
        // roughly 100 m north within 10 seconds
        gps.record(latitude: 60.17, at: now.addingTimeInterval(-10))
        gps.record(latitude: 60.1709, at: now)
        waitUntil(timeout: 15) { speeds.values.last != initial }
    }
    
    func testSingleSlowLocationDoesNotPauseAutomatically() {
        let builder = WorkoutBuilder(workoutType: .running)
        let gps = FakeLocationComponent(builder: builder)
        let autoPause = AutoPauseDetection(builder: builder)

        startRecording(builder, gps: gps)
        spin(for: 0.3)
        let start = Date()
        gps.send(speed: 0, at: start)
        gps.send(speed: 0, at: start.addingTimeInterval(2))
        spin(for: 0.5)
        XCTAssertEqual(builder.status, .recording)
        _ = autoPause
    }

    func testStandingStillPausesAutomaticallyAndMovingResumes() {
        let builder = WorkoutBuilder(workoutType: .running)
        let gps = FakeLocationComponent(builder: builder)
        let autoPause = AutoPauseDetection(builder: builder)

        startRecording(builder, gps: gps)
        spin(for: 0.3)
        let start = Date()
        for second in 0...6 {
            gps.send(speed: 0, at: start.addingTimeInterval(Double(second)))
        }
        waitUntil { builder.status == .autoPaused }

        gps.send(speed: 3, at: start.addingTimeInterval(7))
        waitUntil { builder.status == .recording }
        _ = autoPause
    }

    func testStoppingPublishesCompletionAndBuilderCanRecordAgain() {
        let builder = WorkoutBuilder(workoutType: .running)
        let gps = FakeLocationComponent(builder: builder)
        let handlers = Recorder<WorkoutCompletionActionHandler>()
        builder.completion.sink(receiveValue: handlers.append).store(in: &cancellables)

        startRecording(builder, gps: gps)
        builder.stop()
        waitUntil { handlers.values.count == 1 }
        XCTAssertEqual(builder.status, .ready)

        // the second workout must be possible without the GPS reporting its readiness again
        builder.start()
        waitUntil { builder.status == .recording }
    }
}
