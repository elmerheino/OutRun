# Shared helpers

Small helpers used across the app.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class AsyncCounter["AsyncCounter"] {
        <<actor>>
        value: Int
    }
    class ExternalURL["ExternalURL"] {
        <<enum>>
        repository
        support
    }
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`AsyncCounter`](../../App/Shared/Helpers/AsyncCounter.swift) | actor | – | – |
| [`ExternalURL`](../../App/Shared/Helpers/ExternalURL.swift) | enum | – | The external web and mail addresses referenced throughout the app. |
