//
// joe's workout app, a modified version of OutRun by Tim Fraedrich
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

import CoreGraphics
import Foundation
@testable import JoesWorkoutApp
import Testing

/// Reads text laid out like a photo of a Concept2 PM5 in "Just Row", with the variations text recognition tends to produce.
@Suite("Rowing Monitor Reading Tests")
struct RowingMonitorReadingTests {

    /// A recognised text at a pixel position, measured from the top left of a 1125 × 2436 photo.
    private static func text(_ string: String, _ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) -> RecognizedText {
        let size = CGSize(width: 1125, height: 2436)
        return RecognizedText(
            text: string,
            box: CGRect(x: x / size.width, y: 1 - (y + height) / size.height, width: width / size.width, height: height / size.height)
        )
    }

    private static let photo: [RecognizedText] = [
        text("concept 2", 120, 330, 520, 90), text("PM5", 955, 340, 120, 60),
        text("30:06", 285, 500, 280, 100), text("27", 670, 505, 120, 90), text("s/m", 815, 520, 50, 70),
        text("2:01", 315, 620, 325, 140), text("/500m", 695, 715, 115, 40),
        text("7313", 325, 785, 235, 85), text("m", 570, 835, 35, 30),
        text("2:03.5", 330, 915, 290, 80), text("ave", 655, 915, 70, 35), text("/500m", 655, 960, 110, 35),
        text("21", 510, 1015, 100, 80), text("split", 655, 1012, 70, 35), text("meters", 655, 1060, 125, 30),
        text("14715", 335, 1110, 285, 85), text("projected", 655, 1110, 170, 35), text("m 1:00:00", 655, 1157, 205, 35),
        text("Units", 335, 1320, 100, 40), text("Display", 590, 1315, 140, 45), text("Menu", 945, 1320, 110, 40),
    ]

    private static func photo(replacing replacements: [String: String] = [:], removing removed: Set<String> = []) -> [RecognizedText] {
        photo
            .filter { !removed.contains($0.text) }
            .map { RecognizedText(text: replacements[$0.text] ?? $0.text, box: $0.box) }
    }

    @Test("Reads the main workout screen")
    func readsWorkoutScreen() throws {
        let reading = try #require(RowingMonitorReading.parse(Self.photo))
        #expect(reading.elapsedTime == 30 * 60 + 6)
        #expect(reading.distance == 7313)
        #expect(reading.averagePace == 2 * 60 + 3.5)
        #expect(reading.strokeRate == 27)
        #expect(reading.estimatedStrokes == 813)
    }

    @Test("Reads figures whose unit was recognised with them")
    func readsJoinedUnits() throws {
        let reading = try #require(RowingMonitorReading.parse(Self.photo(replacing: ["7313": "7313 m", "27": "27s/m"], removing: ["m", "s/m"])))
        #expect(reading.distance == 7313)
        #expect(reading.strokeRate == 27)
    }

    @Test("Reads digits recognised as letters")
    func readsMisreadDigits() throws {
        let reading = try #require(RowingMonitorReading.parse(Self.photo(replacing: ["30:06": "30:O6", "7313": "73l3"])))
        #expect(reading.elapsedTime == 30 * 60 + 6)
        #expect(reading.distance == 7313)
    }

    @Test("Reads an elapsed time of more than an hour")
    func readsHours() throws {
        let reading = try #require(RowingMonitorReading.parse(Self.photo(replacing: ["30:06": "1:02:41"])))
        #expect(reading.elapsedTime == 3600 + 2 * 60 + 41)
    }

    @Test("Ignores the projected distance and the split")
    func ignoresOtherFigures() throws {
        let reading = try #require(RowingMonitorReading.parse(Self.photo(removing: ["7313", "m"])))
        // without the distance it is worked out from the average pace instead of taken from the projected distance or the split
        #expect(reading.distance == ((30 * 60 + 6) / 123.5 * 500).rounded())
    }

    @Test("Finds nothing without an elapsed time")
    func requiresElapsedTime() {
        // the other times on screen are labelled as paces or the projection, so none of them is taken for the elapsed time
        #expect(RowingMonitorReading.parse(Self.photo(removing: ["30:06"])) == nil)
        #expect(RowingMonitorReading.parse([Self.text("concept 2", 120, 330, 520, 90)]) == nil)
    }
}
