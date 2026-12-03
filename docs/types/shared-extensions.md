# Shared extensions

Extensions of system types used across the app.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class Binding_Variable["Binding.Variable"] {
        <<class>>
        value: Value
        binding: Binding~Value~
    }
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`Binding.Variable`](../../App/Shared/Extensions/Binding.swift) | class | – | – |
