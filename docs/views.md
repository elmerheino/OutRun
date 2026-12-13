# Views and navigation

How the app's main views lead to each other. Arrows are labelled with how the next view is shown:

- **tab**: one of the tabs of the main screen,
- **push**: pushed onto the current navigation stack,
- **sheet**: a sheet over the current view,
- **full screen**: covers the whole screen,
- **shows**: replaces the whole window, depending on the app's state.

Navigation goes through [TFRouting](https://github.com/timfraedrich/TFRouting): a view asks for a route, for example
`WorkoutDetailRoute`, and the routing scopes decide how it is shown. That is why the same view can be pushed in one
place and shown full screen in another. The scopes are `MainRoutingScope`, `MainTabRoutingScope`,
`CalendarRoutingScope`, `WorkoutDetailRoutingScope` and `SettingsRoutingScope`.

[← Documentation](README.md)

## Overview

```mermaid
flowchart TD
    app(["joe's workout app<br/>JoesWorkoutApp"])

    app -- "shows: data from the<br/>first app version" --> legacy["Legacy migration<br/>LegacyMigrationView"]
    app -- "shows: first launch" --> setup["Setup<br/>SetupScene"]
    app -- "shows: ready" --> main["Main screen<br/>MainScene"]
    app -- "shows: failed" --> error["Error<br/>ErrorNotice"]

    main -- tab --> workouts["Workouts<br/>WorkoutsTabScene"]
    main -- tab --> dashboard["Dashboard<br/>DashboardScene"]

    workouts -- "full screen<br/>(recording bubble)" --> recording["Recording<br/>RecordingScene"]
    dashboard -- "full screen<br/>(recording bubble)" --> recording

    workouts -- sheet --> calendar["Calendar<br/>CalendarScene"]
    workouts -- sheet --> settings["Settings<br/>SettingsScene"]
    workouts -- "full screen" --> detail["Workout detail<br/>WorkoutDetailScene"]

    dashboard -- push --> distance["Distance calendar<br/>DistanceCalendarScene"]
    dashboard -- push --> routes["Routes map<br/>RoutesMapScene"]
    dashboard -- push --> training["Training load<br/>TrainingLoadScene"]

    recording -- "sheet: add manually" --> edit["Edit workout<br/>WorkoutEditScene"]
    recording -- "sheet: scan rowing machine" --> rowingScan["Rowing machine scan<br/>RowingScanScene"]
    recording -- "sheet: log gym workout" --> edit
    rowingScan -- "sheet: filled in<br/>from the photo" --> edit
    recording -- "full screen: when saved" --> detail

    detail -- push --> edit
    detail -- push --> map["Workout map<br/>WorkoutMapScene"]
    detail -- sheet --> share["Workout image<br/>WorkoutShareScene"]
```

## Dashboard

```mermaid
flowchart LR
    dashboard["Dashboard<br/>DashboardScene"]
    dashboard -- "push: distance widget<br/>YearDistanceWidget" --> distance["Distance calendar<br/>DistanceCalendarScene"]
    dashboard -- "push: map widget<br/>RoutesMapWidget" --> routes["Routes map<br/>RoutesMapScene"]
    dashboard -- "push: training widget<br/>TrainingLoadWidget" --> training["Training load<br/>TrainingLoadScene"]

    distance -- "push: a day with<br/>several workouts" --> selection["Workouts on a day<br/>WorkoutSelectionScene"]
    distance -- "full screen: a day<br/>with one workout" --> detail["Workout detail<br/>WorkoutDetailScene"]
    selection -- "full screen" --> detail

    routes -- "full screen: from the<br/>selected workout's card" --> detail
```

The routes map shows the summary card (`RoutesMapSummaryCard`) of the workouts in view, the card of a selected
workout, and count bubbles (`RouteClusterBubble`) when zoomed out.

The training load scene shows the fitness (CTL), fatigue (ATL), form (TSB) and weekly ramp rate of the performance
management chart for a selectable period and sport, with the zones of each chart (`TrainingLoadChart`) and the number
of days spent in them.

## Calendar

The calendar is a sheet with its own navigation stack, so everything opened from it is pushed.

```mermaid
flowchart LR
    calendar["Calendar<br/>CalendarScene"]
    calendar -- "push: a day with<br/>several workouts" --> selection["Workouts on a day<br/>WorkoutSelectionScene"]
    calendar -- "push: a day with<br/>one workout" --> detail["Workout detail<br/>WorkoutDetailScene"]
    selection -- push --> detail
    detail -- push --> edit["Edit workout<br/>WorkoutEditScene"]
    detail -- push --> map["Workout map<br/>WorkoutMapScene"]
```

## Workout detail

```mermaid
flowchart LR
    detail["Workout detail<br/>WorkoutDetailScene"]
    detail -- "push: edit" --> edit["Edit workout<br/>WorkoutEditScene"]
    detail -- "push: map or a chart" --> map["Workout map<br/>WorkoutMapScene"]
    detail -- "sheet: share › image" --> share["Workout image<br/>WorkoutShareScene"]
    detail -- "share › file" --> export["System share sheet<br/>(backup or GPX file)"]
    share -- "full screen: take photo" --> camera["Camera<br/>CameraPicker"]
    share -- "choose photo" --> photos["Photo picker<br/>PhotosPicker"]
    share -- "share" --> shareSheet["System share sheet<br/>(image)"]
```

## Settings

```mermaid
flowchart LR
    settings["Settings<br/>SettingsScene"]
    settings -- push --> profile["Profile<br/>ProfileScene"]
    settings -- push --> units["Units<br/>UnitSettingsScene"]
    settings -- push --> recordingSettings["Recording<br/>RecordingSettingsScene"]
    settings -- push --> health["Apple Health<br/>HealthSettingsScene"]
    settings -- push --> backup["Backup<br/>BackupSettingsScene"]
    settings -- push --> cache["Cache<br/>CacheSettingsScene"]
    settings -- push --> legal["Terms, privacy policy, about<br/>LegalDocumentScene"]
    settings -- "share sheet" --> logs["Log export<br/>LogExporter"]
    settings -- "opens" --> external["System settings, source code,<br/>issues on GitHub"]
    backup -- "file picker" --> files["Import or export a backup"]
```

## Adding a workout without recording

The start screen of a recording has an "Add Manually" menu with three ways to add a workout.

```mermaid
flowchart LR
    recording["Recording<br/>RecordingScene"]
    recording -- "sheet: enter manually" --> edit["Edit workout<br/>WorkoutEditScene"]
    recording -- "sheet: scan rowing machine" --> scan["Rowing machine scan<br/>RowingScanScene"]
    scan -- "full screen: take photo" --> camera["Camera<br/>CameraPicker"]
    scan -- "choose photo" --> photos["Photo picker<br/>PhotosPicker"]
    scan -- "continue: sheet, filled in<br/>with a WorkoutDraft" --> edit
    recording -- "sheet: log gym workout" --> edit
    edit -- "sheet: add exercise" --> picker["Exercise picker<br/>StrengthExercisePicker"]
```

`RowingMonitorScanner` reads the photo with Apple's on-device text recognition (Vision), and `RowingMonitorReading` picks the
elapsed time, distance, average pace and stroke rate out of the recognised text.

"Log Gym Workout" opens the form as a strength training workout of the last hour. For strength training the form replaces the
distance and repetitions with `StrengthExercisesFormSections`, a section per exercise with a row per set (repetitions and weight).
An exercise is chosen in `StrengthExercisePicker` from the common exercises grouped by muscle group, or named by searching for it,
and starts with the sets it was last done with.

When strength training is chosen and the recording is started, `RecordingScene` shows `StrengthRecordingView` instead of the
map: the duration, the rest since the last finished set, the sets, volume and energy so far, and the same exercise sections, in
which each set is marked as done as it is finished. Every change is saved to the recording right away
(`WorkoutRecorder.updateExercises`), so it survives the app being terminated. When the workout ends only the sets marked as done
are kept, or every set with repetitions if none was marked.

## Setup and legacy migration

```mermaid
flowchart LR
    setup["Setup<br/>SetupScene"] -- "sheet: terms or<br/>privacy policy" --> legal["LegalDocumentScene"]
    setup -- "when finished" --> main["Main screen<br/>MainScene"]
    legacy["Legacy migration<br/>LegacyMigrationView"] -- "sheet: terms or<br/>privacy policy" --> legal
    legacy -- "when finished" --> main
```

## Outside the app

- **Live Activity** (`Widgets/WorkoutLiveActivity`): shows a running recording on the lock screen and in the Dynamic
  Island. It is started and updated by `WorkoutLiveActivityService` in the app. During strength training it shows the rest since
  the last set, the sets done and the next set instead of the distance, with a "Set Done" button: `CompleteStrengthSetIntent` is a
  live activity intent, so it runs in the app, which marks the next set as done (`WorkoutRecorder.completeNextStrengthSet`).
