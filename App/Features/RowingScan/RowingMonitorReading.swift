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

/// A piece of text recognised in a photo, with where it was found.
struct RecognizedText: Sendable {
    let text: String
    /// The text's bounds in normalised coordinates with the origin in the lower left, as Vision reports them.
    let box: CGRect
}

/// The figures read from a photo of a rowing machine's monitor, such as a Concept2 PM5.
struct RowingMonitorReading: Hashable, Sendable {

    /// The elapsed time shown by the monitor.
    var elapsedTime: TimeInterval
    /// The distance in metres.
    var distance: Double
    /// The average time per 500 metres, if the monitor shows it.
    var averagePace: TimeInterval?
    /// The current stroke rate in strokes per minute, if the monitor shows it.
    var strokeRate: Int?

    /// The number of strokes estimated from the stroke rate shown, which is the current rate rather than the average.
    var estimatedStrokes: Int? {
        guard let strokeRate, elapsedTime > 0 else { return nil }
        return Int((Double(strokeRate) * elapsedTime / 60).rounded())
    }

    // MARK: Parsing

    /// Words of rows that show something other than the workout's elapsed time or distance.
    private static let otherRowWords = ["projected", "split", "ave", "avg", "/500", "cal", "watt", "/hr", "rest", "interval"]

    /// Reads the figures from text recognised on the monitor's main workout screen.
    ///
    /// The monitor shows the elapsed time and stroke rate in the top row, the current pace below them, then the distance, and further
    /// down the average pace and other figures, each labelled. The elapsed time is the topmost time on screen; the distance is the
    /// topmost plain number of metres that is not labelled as something else, such as the projected distance.
    ///
    /// - returns: The figures, or `nil` if the elapsed time or the distance could not be found.
    static func parse(_ texts: [RecognizedText]) -> RowingMonitorReading? {
        let screenRows = rows(of: texts)

        var elapsedTime: TimeInterval?
        var strokeRate: Int?
        var timeRowIndex: Int?
        for (index, row) in screenRows.enumerated() {
            let text = row.lowercased()
            guard !otherRowWords.contains(where: { text.contains($0) }) else { continue }
            guard let found = time(in: row), !found.hasTenths else { continue }
            elapsedTime = found.seconds
            timeRowIndex = index
            // the stroke rate is shown next to the elapsed time
            let rest = row.replacingOccurrences(of: found.text, with: " ")
            strokeRate = rest.matches(of: /\d+/).compactMap { Int($0.output) }.first { (10...70).contains($0) }
            break
        }

        var averagePace: TimeInterval?
        var distance: Double?
        for (index, row) in screenRows.enumerated() where index != timeRowIndex {
            let text = row.lowercased()
            if averagePace == nil, text.contains("ave") || text.contains("avg"), let found = time(in: row) {
                averagePace = found.seconds
            }
            if distance == nil, !otherRowWords.contains(where: { text.contains($0) }), time(in: row) == nil {
                let compact = text.filter { !$0.isWhitespace }
                // "500m" on its own is the unit label of the current pace, read apart from it
                if compact != "500m", let match = compact.wholeMatch(of: /(\d{2,6})m?/), let value = Double(match.output.1), value >= 10 {
                    distance = value
                }
            }
        }

        guard let elapsedTime, elapsedTime > 0 else { return nil }
        if distance == nil, let averagePace, averagePace > 0 {
            distance = (elapsedTime / averagePace * 500).rounded()
        }
        guard let distance else { return nil }
        return RowingMonitorReading(elapsedTime: elapsedTime, distance: distance, averagePace: averagePace, strokeRate: strokeRate)
    }

    /// The first time in `text`, written as `m:ss`, `h:mm:ss` or either with tenths of a second, such as `2:03.5`.
    static func time(in text: String) -> (seconds: TimeInterval, hasTenths: Bool, text: String)? {
        guard let match = text.firstMatch(of: /\b(\d{1,2}):(\d{2})(?::(\d{2}))?(?:\.(\d))?\b/) else { return nil }
        let output = match.output
        guard let first = Double(output.1), let second = Double(output.2) else { return nil }
        var seconds: Double
        if let third = output.3, let thirdValue = Double(third) {
            seconds = first * 3600 + second * 60 + thirdValue
        } else {
            seconds = first * 60 + second
        }
        if let tenths = output.4, let tenthsValue = Double(tenths) {
            seconds += tenthsValue / 10
        }
        return (seconds, output.4 != nil, String(output.0))
    }

    /// Joins the recognised texts into rows of the screen, from top to bottom, with the texts of a row from left to right.
    ///
    /// Texts belong to the same row if their vertical centres are less than half the height of the taller one apart, which keeps small
    /// labels next to a large figure, such as "ave /500m", in its row.
    static func rows(of texts: [RecognizedText]) -> [String] {
        var rows: [[RecognizedText]] = []
        for text in texts.map(cleaned).sorted(by: { $0.box.midY > $1.box.midY }) {
            if let index = rows.firstIndex(where: { row in
                row.contains { abs($0.box.midY - text.box.midY) < max($0.box.height, text.box.height) / 2 }
            }) {
                rows[index].append(text)
            } else {
                rows.append([text])
            }
        }
        return rows.map { row in
            row.sorted { $0.box.minX < $1.box.minX }.map(\.text).joined(separator: " ")
        }
    }

    /// Fixes letters that text recognition commonly reads instead of digits in a figure.
    private static func cleaned(_ text: RecognizedText) -> RecognizedText {
        let digits = text.text.filter(\.isNumber).count
        let letters = text.text.filter(\.isLetter).count
        guard digits > 0, digits >= letters else { return text }
        let fixed = String(text.text.map { character -> Character in
            switch character {
            case "O", "o", "D": "0"
            case "l", "I", "|": "1"
            case "S": "5"
            case "B": "8"
            default: character
            }
        })
        return RecognizedText(text: fixed, box: text.box)
    }
}
