# Rowing machine scan

Adding an indoor rowing workout from a photo of the rowing machine's monitor.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class RecognizedText["RecognizedText"] {
        <<struct>>
        text: String
        box: CGRect
    }
    class RowingMonitorReading["RowingMonitorReading"] {
        <<struct>>
        elapsedTime: TimeInterval
        distance: Double
        averagePace: TimeInterval?
        strokeRate: Int?
        estimatedStrokes: Int?
        otherRowWords
    }
    class RowingMonitorScanner["RowingMonitorScanner"] {
        <<enum>>
    }
    class RowingMonitorScanner_ScanError["RowingMonitorScanner.ScanError"] {
        <<enum>>
        errorDescription: String?
        case unreadableImage
        case noFiguresFound
    }
    class RowingReadingList["RowingReadingList"] {
        <<struct>>
        reading: RowingMonitorReading
    }
    class RowingScanScene["RowingScanScene"] {
        <<struct>>
        onScanned: ❨WorkoutDraft❩ → Void
        dismiss
        photo: UIImage?
        photoDate: Date
        showCamera
        pickedPhoto: PhotosPickerItem?
        isScanning: Bool
    }
    class RowingScanScene_Phase["RowingScanScene.Phase"] {
        <<enum>>
        case waiting
        case scanning
        case read❨RowingMonitorReading❩
        case failed❨Error❩
    }
    class WorkoutDraft["WorkoutDraft"] {
        <<Workout editing>>
    }
    RowingMonitorScanner *-- RowingMonitorScanner_ScanError
    RowingReadingList --> RowingMonitorReading : reading
    RowingScanScene --> WorkoutDraft : onScanned
    RowingScanScene *-- RowingScanScene_Phase
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`RecognizedText`](../../App/Features/RowingScan/RowingMonitorReading.swift) | struct | Sendable | A piece of text recognised in a photo, with where it was found. |
| [`RowingMonitorReading`](../../App/Features/RowingScan/RowingMonitorReading.swift) | struct | Hashable, Sendable | The figures read from a photo of a rowing machine's monitor, such as a Concept2 PM5. |
| [`RowingMonitorScanner`](../../App/Features/RowingScan/RowingMonitorScanner.swift) | enum | – | Reads a rowing machine's monitor from a photo with the on-device text recognition of the Vision framework. |
| [`RowingMonitorScanner.ScanError`](../../App/Features/RowingScan/RowingMonitorScanner.swift) | enum | LocalizedError | – |
| [`RowingReadingList`](../../App/Features/RowingScan/RowingScanScene.swift) | struct | View | The figures read from the monitor, for checking before they are used. |
| [`RowingScanScene`](../../App/Features/RowingScan/RowingScanScene.swift) | struct | View | Adds an indoor rowing workout from a photo of the rowing machine's monitor: the figures are read from the photo and shown for checking before they are filled into the form for a new workout. |
| [`RowingScanScene.Phase`](../../App/Features/RowingScan/RowingScanScene.swift) | enum | – | – |
