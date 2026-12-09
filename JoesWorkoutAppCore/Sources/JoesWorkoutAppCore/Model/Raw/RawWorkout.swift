//
// OutRun
// Copyright (C) 2025 Tim Fraedrich
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program. If not, see https://www.gnu.org/licenses/.
//

import Foundation

public struct RawWorkout: Codable, Sendable, WorkoutProtocol {
    
    public var id: UUID
    public var type: WorkoutType
    public var distance: Double
    public var startDate: Date
    public var endDate: Date?
    public var energy: Double?
    public var repetitions: Int?
    public var isRace: Bool
    public var name: String?
    public var comment: String?
    public var creationDate: Date
    public var lastEditDate: Date
    public var source: WorkoutSource
    
    public var heartRates: [RawWorkoutHeartRateDataSample]
    public var route: [RawWorkoutRouteDataSample]
    public var pauses: [RawWorkoutPause]
    public var events: [RawWorkoutEvent]
    public var serviceMappings: [RawSyncServiceMapping]
    public var exercises: [StrengthExercise]
    
    public init(
        id: UUID,
        type: WorkoutType,
        distance: Double,
        startDate: Date,
        endDate: Date?,
        energy: Double?,
        repetitions: Int?,
        isRace: Bool,
        name: String?,
        comment: String?,
        creationDate: Date,
        lastEditDate: Date,
        source: WorkoutSource,
        heartRates: [RawWorkoutHeartRateDataSample] = [],
        route: [RawWorkoutRouteDataSample] = [],
        pauses: [RawWorkoutPause] = [],
        events: [RawWorkoutEvent] = [],
        serviceMappings: [RawSyncServiceMapping] = [],
        exercises: [StrengthExercise] = []
    ) {
        self.id = id
        self.type = type
        self.distance = distance
        self.startDate = startDate
        self.endDate = endDate
        self.energy = energy
        self.repetitions = repetitions
        self.isRace = isRace
        self.name = name
        self.comment = comment
        self.creationDate = creationDate
        self.lastEditDate = lastEditDate
        self.source = source
        self.heartRates = heartRates
        self.route = route
        self.pauses = pauses
        self.events = events
        self.serviceMappings = serviceMappings
        self.exercises = exercises
    }
    
    public init(workout: any WorkoutProtocol) {
        self.init(
            id: workout.id,
            type: workout.type,
            distance: workout.distance,
            startDate: workout.startDate,
            endDate: workout.endDate,
            energy: workout.energy,
            repetitions: workout.repetitions,
            isRace: workout.isRace,
            name: workout.name,
            comment: workout.comment,
            creationDate: workout.creationDate,
            lastEditDate: workout.lastEditDate,
            source: workout.source,
            heartRates: workout.heartRates.map(RawWorkoutHeartRateDataSample.init).sorted(using: SortDescriptor(\.timestamp)),
            route: workout.route.map(RawWorkoutRouteDataSample.init).sorted(using: SortDescriptor(\.timestamp)),
            pauses: workout.pauses.map(RawWorkoutPause.init).sorted(using: SortDescriptor(\.startDate)),
            events: workout.events.map(RawWorkoutEvent.init).sorted(using: SortDescriptor(\.timestamp)),
            serviceMappings: workout.serviceMappings.map(RawSyncServiceMapping.init).sorted(using: SortDescriptor(\.externalId)),
            exercises: workout.exercises
        )
    }
    
    private enum CodingKeys: String, CodingKey {
        case id, type, distance, startDate, endDate, energy, repetitions, isRace, name, comment, creationDate, lastEditDate, source
        case heartRates, route, pauses, events, serviceMappings, exercises
    }
    
    /// Decodes the workout, treating the exercises as optional so that backups made before they were added can still be read.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            id: try container.decode(UUID.self, forKey: .id),
            type: try container.decode(WorkoutType.self, forKey: .type),
            distance: try container.decode(Double.self, forKey: .distance),
            startDate: try container.decode(Date.self, forKey: .startDate),
            endDate: try container.decodeIfPresent(Date.self, forKey: .endDate),
            energy: try container.decodeIfPresent(Double.self, forKey: .energy),
            repetitions: try container.decodeIfPresent(Int.self, forKey: .repetitions),
            isRace: try container.decode(Bool.self, forKey: .isRace),
            name: try container.decodeIfPresent(String.self, forKey: .name),
            comment: try container.decodeIfPresent(String.self, forKey: .comment),
            creationDate: try container.decode(Date.self, forKey: .creationDate),
            lastEditDate: try container.decode(Date.self, forKey: .lastEditDate),
            source: try container.decode(WorkoutSource.self, forKey: .source),
            heartRates: try container.decode([RawWorkoutHeartRateDataSample].self, forKey: .heartRates),
            route: try container.decode([RawWorkoutRouteDataSample].self, forKey: .route),
            pauses: try container.decode([RawWorkoutPause].self, forKey: .pauses),
            events: try container.decode([RawWorkoutEvent].self, forKey: .events),
            serviceMappings: try container.decode([RawSyncServiceMapping].self, forKey: .serviceMappings),
            exercises: try container.decodeIfPresent([StrengthExercise].self, forKey: .exercises) ?? []
        )
    }
    
    /// Encodes the workout, leaving out the exercises if there are none, as for workouts encoded before they were added.
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(type, forKey: .type)
        try container.encode(distance, forKey: .distance)
        try container.encode(startDate, forKey: .startDate)
        try container.encodeIfPresent(endDate, forKey: .endDate)
        try container.encodeIfPresent(energy, forKey: .energy)
        try container.encodeIfPresent(repetitions, forKey: .repetitions)
        try container.encode(isRace, forKey: .isRace)
        try container.encodeIfPresent(name, forKey: .name)
        try container.encodeIfPresent(comment, forKey: .comment)
        try container.encode(creationDate, forKey: .creationDate)
        try container.encode(lastEditDate, forKey: .lastEditDate)
        try container.encode(source, forKey: .source)
        try container.encode(heartRates, forKey: .heartRates)
        try container.encode(route, forKey: .route)
        try container.encode(pauses, forKey: .pauses)
        try container.encode(events, forKey: .events)
        try container.encode(serviceMappings, forKey: .serviceMappings)
        if !exercises.isEmpty {
            try container.encode(exercises, forKey: .exercises)
        }
    }
}
