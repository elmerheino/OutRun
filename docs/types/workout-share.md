# Workout images

Sharing a workout as an image.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class CameraPicker["CameraPicker"] {
        <<struct>>
        onCapture: ❨UIImage❩ → Void
        onCancel: ❨❩ → Void
        isAvailable: Bool
    }
    class CameraPicker_Coordinator["CameraPicker.Coordinator"] {
        <<class>>
        onCapture: ❨UIImage❩ → Void
        onCancel: ❨❩ → Void
    }
    class RouteShape["RouteShape"] {
        <<struct>>
        points: [CGPoint]
    }
    class WorkoutMapShareCard["WorkoutMapShareCard"] {
        <<struct>>
        side: CGFloat
        mapInsets
        content: WorkoutShareContent
        mapImage: UIImage?
    }
    class WorkoutPhotoShareImage["WorkoutPhotoShareImage"] {
        <<struct>>
        width: CGFloat
        content: WorkoutShareContent
        photo: UIImage
    }
    class WorkoutShareChart["WorkoutShareChart"] {
        <<struct>>
        samples: [WorkoutShareContent.ChartSample]
        color: Color
    }
    class WorkoutShareContent["WorkoutShareContent"] {
        <<struct>>
        workoutID: UUID
        type: WorkoutType
        startDate: Date
        distance: WorkoutMetric.ValueRepresentation?
        duration: WorkoutMetric.ValueRepresentation?
        pace: WorkoutMetric.ValueRepresentation?
        speed: WorkoutMetric.ValueRepresentation?
        energy: WorkoutMetric.ValueRepresentation?
        paceUnitSymbol: String
        coordinates: [CLLocationCoordinate2D]
        routeShape: [CGPoint]
        routeAspectRatio: CGFloat
        chartSamples: [ChartSample]
        chartShowsPace: Bool
        … 2 more
    }
    class WorkoutShareContent_ChartSample["WorkoutShareContent.ChartSample"] {
        <<struct>>
        id: Int
        offset: TimeInterval
        value: Double
    }
    class WorkoutShareFigure["WorkoutShareFigure"] {
        <<struct>>
        label: String
        value: WorkoutMetric.ValueRepresentation?
        suffix: String?
        valueFont: Font
    }
    class WorkoutShareRenderer["WorkoutShareRenderer"] {
        <<enum>>
    }
    class WorkoutShareScene["WorkoutShareScene"] {
        <<struct>>
        userPreferences: UserPreferences
        workout: any WorkoutProtocol
        mode: Mode
        content: WorkoutShareContent?
        mapCard: UIImage?
        isRenderingMapCard
        photo: UIImage?
        photoImage: UIImage?
        showCamera
        pickedPhoto: PhotosPickerItem?
    }
    class WorkoutShareScene_Mode["WorkoutShareScene.Mode"] {
        <<enum>>
        id: String
        titleKey: LocalizedStringKey
        case map
        case photo
    }
    class WorkoutShareTitle["WorkoutShareTitle"] {
        <<struct>>
        content: WorkoutShareContent
    }
    class WorkoutShareWordmark["WorkoutShareWordmark"] {
        <<struct>>
    }
    class WorkoutType["WorkoutType"] {
        <<Core: model>>
    }
    class WorkoutMetric_ValueRepresentation["WorkoutMetric.ValueRepresentation"] {
        <<Core: statistics>>
    }
    class UserPreferences["UserPreferences"] {
        <<Core: preferences>>
    }
    class WorkoutProtocol["WorkoutProtocol"] {
        <<Core: model>>
    }
    CameraPicker *-- CameraPicker_Coordinator
    WorkoutMapShareCard --> WorkoutShareContent : content
    WorkoutPhotoShareImage --> WorkoutShareContent : content
    WorkoutShareChart --> WorkoutShareContent_ChartSample : samples
    WorkoutShareContent --> WorkoutType : type
    WorkoutShareContent --> WorkoutMetric_ValueRepresentation : distance
    WorkoutShareContent --> WorkoutShareContent_ChartSample : chartSamples
    WorkoutShareContent *-- WorkoutShareContent_ChartSample
    WorkoutShareFigure --> WorkoutMetric_ValueRepresentation : value
    WorkoutShareScene --> UserPreferences : userPreferences
    WorkoutShareScene --> WorkoutProtocol : workout
    WorkoutShareScene --> WorkoutShareScene_Mode : mode
    WorkoutShareScene --> WorkoutShareContent : content
    WorkoutShareScene *-- WorkoutShareScene_Mode
    WorkoutShareTitle --> WorkoutShareContent : content
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`CameraPicker`](../../App/Features/WorkoutShare/CameraPicker.swift) | struct | UIViewControllerRepresentable | The system camera for taking a single photo, with its own switch between the front and back camera. |
| [`CameraPicker.Coordinator`](../../App/Features/WorkoutShare/CameraPicker.swift) | class | NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate | – |
| [`RouteShape`](../../App/Features/WorkoutShare/WorkoutShareContent.swift) | struct | Shape | The route drawn as a line in the rect it is given; use it with `aspectRatio(_:contentMode:)` to keep the route's proportions. |
| [`WorkoutMapShareCard`](../../App/Features/WorkoutShare/WorkoutShareImages.swift) | struct | View | The square image of a workout: its route on a map, the key figures and the pace chart faintly along the bottom. |
| [`WorkoutPhotoShareImage`](../../App/Features/WorkoutShare/WorkoutShareImages.swift) | struct | View | A photo with the shape of the workout's route drawn onto it and the pace and speed below the shape. |
| [`WorkoutShareChart`](../../App/Features/WorkoutShare/WorkoutShareContent.swift) | struct | View | A chart without axes showing how the pace or speed developed during the workout, higher meaning faster. |
| [`WorkoutShareContent`](../../App/Features/WorkoutShare/WorkoutShareContent.swift) | struct | – | Everything the shareable workout images show, taken from a workout once so the images can be rendered without it. |
| [`WorkoutShareContent.ChartSample`](../../App/Features/WorkoutShare/WorkoutShareContent.swift) | struct | Identifiable | A point of the pace or speed chart. |
| [`WorkoutShareFigure`](../../App/Features/WorkoutShare/WorkoutShareContent.swift) | struct | View | A figure with a small caption above it, as shown on the shareable images. |
| [`WorkoutShareRenderer`](../../App/Features/WorkoutShare/WorkoutShareImages.swift) | enum | – | – |
| [`WorkoutShareScene`](../../App/Features/WorkoutShare/WorkoutShareScene.swift) | struct | View | Creates an image of a workout to share: either a square card with the route on a map, or a photo taken with the camera with the route and figures drawn onto it. |
| [`WorkoutShareScene.Mode`](../../App/Features/WorkoutShare/WorkoutShareScene.swift) | enum | String, CaseIterable, Identifiable | – |
| [`WorkoutShareTitle`](../../App/Features/WorkoutShare/WorkoutShareContent.swift) | struct | View | The sport and the date of the workout on the shareable images. |
| [`WorkoutShareWordmark`](../../App/Features/WorkoutShare/WorkoutShareContent.swift) | struct | View | The small joe's workout app mark on the shareable images. |
