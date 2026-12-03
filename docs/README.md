# Documentation

- **[Views and navigation](views.md)**: how the app's screens lead to each other.
- **[Types](types/README.md)**: every struct, class, enum, actor and protocol, grouped by area, with a class diagram
  per area. Generated from the code by [`Scripts/generate_type_diagrams.py`](../Scripts/generate_type_diagrams.py).

The diagrams are written in [Mermaid](https://mermaid.js.org), which GitHub renders as vector graphics directly in
the Markdown files. To change one, edit the text in the `mermaid` code block; the [Mermaid Live
Editor](https://mermaid.live) previews it while editing.

## Structure

```mermaid
flowchart TB
    subgraph device["iPhone"]
        subgraph app["App target: JoesWorkoutApp"]
            features["Features<br/>App/Features"]
            shared["Shared views and helpers<br/>App/Shared"]
            features --> shared
        end
        subgraph widgets["Widget extension: JoesWorkoutAppWidgets"]
            live["Workout Live Activity<br/>Widgets/WorkoutLiveActivity"]
        end
        subgraph core["Package: JoesWorkoutAppCore"]
            entry["JoesWorkoutAppCore<br/>setup and status"]
            model["Model<br/>SwiftData schema"]
            database["Database"]
            recorder["WorkoutRecorder<br/>location and altitude"]
            sync["SyncManager<br/>Apple Health"]
            statistics["Statistics<br/>metrics and impact"]
            prefs["UserPreferences"]
            coreViews["Shared views<br/>maps, cards, metric texts"]
            entry --> database --> model
            entry --> recorder
            entry --> sync --> database
            entry --> prefs
            statistics --> model
        end
        app --> core
        widgets --> core
        appGroup[("App group container<br/>database and preferences")]
        database --> appGroup
        prefs --> appGroup
        health[("Apple Health")]
        sync <--> health
    end
```

The app target holds the screens. The core package holds everything that isn't specific to a screen: the data
model, the database, recording, syncing and the statistics. The app and the widget extension share the database and
preferences through the app group container.

## Main libraries

| Library | Used for |
| --- | --- |
| SwiftData | The database (through `JoesWorkoutAppCore`) |
| [TFRouting](https://github.com/timfraedrich/TFRouting) | Navigation between screens |
| [CoreStore](https://github.com/JohnEstropia/CoreStore) | Reading the database of the app's first major version during the legacy migration |
| [GPXKit](https://codeberg.org/mmllr/GPXKit) | GPX import and export |
| [ZIPFoundation](https://github.com/weichsel/ZIPFoundation) | Backup archives |
| [TFMarkdown](https://github.com/timfraedrich/TFMarkdown) | Showing the legal documents |
| [Glur](https://github.com/joogps/Glur) | The blur on the workout detail |
| [LicensePlist](https://github.com/mono0926/LicensePlist) | The acknowledgements in the system settings |
| [swift-perception](https://github.com/pointfreeco/swift-perception), [swift-async-algorithms](https://github.com/apple/swift-async-algorithms), [Semaphore](https://github.com/groue/Semaphore), [Cache](https://github.com/hyperoslo/Cache), [swift-nio](https://github.com/apple/swift-nio) | Helpers in the core package |
