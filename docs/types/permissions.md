# Permissions

Asking for and showing the status of permissions.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class PermissionItem["PermissionItem"] {
        <<struct>>
        id: String
        title: String
        systemImage: String
        isRequired: Bool
        reason: LocalizedStringKey
        status: PermissionStatus
        resolution: LocalizedStringKey
        resolvableInSystemSettings: Bool
        request: ❨@MainActor ❨❩ async throws → Void❩?
    }
    class PermissionRow["PermissionRow"] {
        <<struct>>
        openURL
        showInfo: Bool
        item: PermissionItem
        highlightsRequest: Bool
        requestAction: ❨❨❩ → Void❩?
        infoAction: ❨❨❩ → Void❩?
    }
    class PermissionStatusIndicator["PermissionStatusIndicator"] {
        <<struct>>
        status: PermissionStatus
        requestAction: ❨❨❩ → Void❩?
        infoAction: ❨❨❩ → Void❩?
    }
    class RecordingPermissionNotice["RecordingPermissionNotice"] {
        <<struct>>
        recorder: WorkoutRecorder
        dismiss: ❨❩ → Void
        requiredPermissionsMissing: Bool
    }
    class PermissionStatus["PermissionStatus"] {
        <<Core>>
    }
    class WorkoutRecorder["WorkoutRecorder"] {
        <<Core: recording>>
    }
    PermissionItem --> PermissionStatus : status
    PermissionRow --> PermissionItem : item
    PermissionStatusIndicator --> PermissionStatus : status
    RecordingPermissionNotice --> WorkoutRecorder : recorder
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`PermissionItem`](../../App/Features/Permissions/PermissionItem.swift) | struct | Identifiable | Everything needed to present a single system permission and its current status to the user. |
| [`PermissionRow`](../../App/Features/Permissions/PermissionRow.swift) | struct | View | – |
| [`PermissionStatusIndicator`](../../App/Features/Permissions/PermissionStatusIndicator.swift) | struct | View | – |
| [`RecordingPermissionNotice`](../../App/Features/Permissions/RecordingPermissionNotice.swift) | struct | View | – |
