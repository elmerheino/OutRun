//
// OutRun
// Copyright (C) 2026 Tim Fraedrich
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
import JoesWorkoutAppCore

extension Calculation {
    
    /// The speed below which no pace is shown, as the pace of standing still is infinite and would dominate the scale of a chart.
    /// - note: 1 m/s corresponds to a pace of 16:40 min/km.
    static let minimumPaceChartSpeed: Float = 1
    
    /// Converts the speeds of a route to paces in seconds per distance unit for charts.
    /// - parameter speedKeyPath: Points to the speed of a sample in metres per second, `nil` if invalid.
    /// - parameter distanceUnit: The distance unit the pace is expressed for, e.g. kilometres for min/km.
    static func calculateSectionedPaces<Sample>(
        from sectionedRoute: CategorizedArray<Bool, Sample>?,
        speed speedKeyPath: KeyPath<Sample, Float?>,
        timestamp timestampKeyPath: KeyPath<Sample, Date>,
        distanceUnit: UnitLength
    ) -> SectionedValues<Float>? {
        let metresPerUnit = Float(distanceUnit.converter.baseUnitValue(fromValue: 1))
        return calculateSectionedValues(from: sectionedRoute, for: speedKeyPath, and: timestampKeyPath) { (speed: Float?) -> Float? in
            guard let speed, speed >= minimumPaceChartSpeed else { return nil }
            return metresPerUnit / speed
        }
    }
}
