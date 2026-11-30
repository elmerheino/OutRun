//
//  TestHelpers.swift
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

extension XCTestCase {

    /// Spins the main run loop until the condition is met or the timeout is reached.
    func waitUntil(timeout: TimeInterval = 5, file: StaticString = #filePath, line: UInt = #line, _ condition: () -> Bool) {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition() && Date() < deadline {
            RunLoop.main.run(until: Date().addingTimeInterval(0.05))
        }
        XCTAssertTrue(condition(), "condition not met within \(timeout) s", file: file, line: line)
    }

    /// Spins the main run loop for the given time, letting timers and queued work run.
    func spin(for duration: TimeInterval) {
        let end = Date().addingTimeInterval(duration)
        while Date() < end {
            RunLoop.main.run(until: Date().addingTimeInterval(0.05))
        }
    }
}

/// A component standing in for the GPS: it reports readiness and feeds locations to a `WorkoutBuilder`.
final class FakeLocationComponent: WorkoutBuilderComponent {

    let readiness = CurrentValueSubject<WorkoutBuilderComponentStatus, Never>(.preparing(FakeLocationComponent.self))
    let currentLocation = PassthroughSubject<TempWorkoutRouteDataSample?, Never>()
    let locations = CurrentValueSubject<[TempWorkoutRouteDataSample], Never>([])

    init(builder: WorkoutBuilder) {
        bind(builder: builder)
    }

    func bind(builder: WorkoutBuilder) {
        _ = builder.tranform(Input(
            readiness: readiness.eraseToAnyPublisher(),
            currentLocation: currentLocation.eraseToAnyPublisher(),
            locations: locations.eraseToAnyPublisher()
        ))
    }

    func becomeReady() {
        readiness.send(.ready(FakeLocationComponent.self))
    }

    func send(speed: Double, at timestamp: Date) {
        currentLocation.send(Self.location(latitude: 60.17, speed: speed, at: timestamp))
    }
    
    /// Records a location as if it was received while recording.
    func record(latitude: Double, at timestamp: Date) {
        locations.send(locations.value + [Self.location(latitude: latitude, speed: 3, at: timestamp)])
    }
    
    static func location(latitude: Double, speed: Double, at timestamp: Date) -> TempWorkoutRouteDataSample {
        TempWorkoutRouteDataSample(
            uuid: nil, timestamp: timestamp, latitude: latitude, longitude: 24.94, altitude: 10,
            horizontalAccuracy: 5, verticalAccuracy: 5, speed: speed, direction: 0
        )
    }
}

/// Thread safe collection of values published on arbitrary queues.
final class Recorder<Value> {
    private let lock = NSLock()
    private var _values: [Value] = []
    var values: [Value] { lock.lock(); defer { lock.unlock() }; return _values }
    func append(_ value: Value) { lock.lock(); _values.append(value); lock.unlock() }
}
