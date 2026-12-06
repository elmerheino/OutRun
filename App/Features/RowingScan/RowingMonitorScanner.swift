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

import ImageIO
import UIKit
import Vision

/// Reads a rowing machine's monitor from a photo with the on-device text recognition of the Vision framework.
enum RowingMonitorScanner {

    enum ScanError: LocalizedError {
        case unreadableImage
        case noFiguresFound

        var errorDescription: String? {
            switch self {
            case .unreadableImage: String(localized: "rowing_scan_error_unreadable_image")
            case .noFiguresFound: String(localized: "rowing_scan_error_no_figures")
            }
        }
    }

    /// Recognises the text in `image` and reads the monitor's figures from it.
    static func scan(_ image: UIImage) async throws -> RowingMonitorReading {
        // recognising text takes a moment, so it runs away from the main actor
        let texts = try await Task.detached(priority: .userInitiated) {
            guard let cgImage = image.cgImage else { throw ScanError.unreadableImage }
            return try recognizeText(in: cgImage, orientation: CGImagePropertyOrientation(image.imageOrientation))
        }.value
        guard let reading = RowingMonitorReading.parse(texts) else { throw ScanError.noFiguresFound }
        return reading
    }

    private static func recognizeText(in image: CGImage, orientation: CGImagePropertyOrientation) throws -> [RecognizedText] {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        // the monitor shows figures and short labels, which language correction would turn into words
        request.usesLanguageCorrection = false
        try VNImageRequestHandler(cgImage: image, orientation: orientation).perform([request])
        return (request.results ?? []).compactMap { observation in
            guard let candidate = observation.topCandidates(1).first else { return nil }
            return RecognizedText(text: candidate.string, box: observation.boundingBox)
        }
    }

    /// The time a photo was taken, from its metadata.
    static func captureDate(of imageData: Data) -> Date? {
        guard let source = CGImageSourceCreateWithData(imageData as CFData, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let exif = properties[kCGImagePropertyExifDictionary] as? [CFString: Any],
              let dateText = exif[kCGImagePropertyExifDateTimeOriginal] as? String
        else { return nil }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy:MM:dd HH:mm:ss"
        if let offset = exif[kCGImagePropertyExifOffsetTimeOriginal] as? String {
            formatter.dateFormat = "yyyy:MM:dd HH:mm:ssxxx"
            return formatter.date(from: dateText + offset)
        }
        formatter.timeZone = .current
        return formatter.date(from: dateText)
    }
}

private extension CGImagePropertyOrientation {

    init(_ orientation: UIImage.Orientation) {
        self = switch orientation {
        case .up: .up
        case .upMirrored: .upMirrored
        case .down: .down
        case .downMirrored: .downMirrored
        case .left: .left
        case .leftMirrored: .leftMirrored
        case .right: .right
        case .rightMirrored: .rightMirrored
        @unknown default: .up
        }
    }
}
