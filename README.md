# joe's workout app

joe's workout app is an iOS app for recording and viewing your workouts. It is a personal fork of the open-source app [OutRun](https://github.com/timfraedrich/OutRun) by Tim Fraedrich, with features added for my own use. It is not affiliated with or endorsed by the author of OutRun.

## Features

- Keep full control over your data: everything stays on your device, without accounts, ads or tracking
- Record running, walking, hiking, cycling, skating, skiing, swimming and indoor rowing, with sport-specific figures and an estimate of each workout's training impact, including a training stress score (TSS) estimated from the MET of the sport
- Log gym workouts, afterwards or live: start a strength training recording to add exercises as you go, tick off each set and see the rest time since the last one, also on the lock screen and in the Dynamic Island, where a button ticks off the next set. Pick each exercise from the common lifts (bench press, overhead press, dumbbell row, squat, front squat, Bulgarian split squat, deadlift and more) or name your own, and enter the repetitions and weight of every set. The volume, the estimated one-rep max of each exercise, and an energy and training load estimate from the number of sets per hour are shown with the workout
- An inverted pace chart, so faster sections are shown higher
- A dashboard with your distance per sport, a distance calendar by day, week, month and year, a training trend that shows whether you are gaining, keeping or losing fitness (following the performance management chart, with fitness, fatigue and form over selectable periods), and a map of all your routes
- Share a workout as an image: a square card with the route on a map, or a photo with the route drawn onto it
- Follow an active recording on the lock screen and in the Dynamic Island with Live Activities
- Browse your workouts in a calendar and edit them afterwards
- Synchronise with Apple Health in both directions
- Export and import your workouts as GPX or JSON backups

### Importing workouts from other apps

[`Scripts/convert_fit_gpx_to_joesworkoutapp.py`](Scripts/convert_fit_gpx_to_joesworkoutapp.py) converts a folder of `.fit` and `.gpx` files, one pair per workout, into a backup archive that the app can import:

```bash
python3 Scripts/convert_fit_gpx_to_joesworkoutapp.py <folder with .fit/.gpx files> <output.zip>
```

## Documentation

The [docs](docs/README.md) folder has diagrams of the [views and navigation](docs/views.md) and of [every type in the code](docs/types/README.md), which GitHub shows directly.

## License

joe's workout app is a modified version of OutRun and, like the original, is published under the GNU General Public License, version 3 or later (GPL-3.0). The full license text can be found in [LICENSE.md](LICENSE.md).

```
joe's workout app, a modified version of OutRun
Copyright (C) 2026 Tim Fraedrich (original work)
Modified in this fork since December 2026.

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with this program. If not, see https://www.gnu.org/licenses/.
```

The copyright and license notices at the top of the source files belong to the original work and are kept as the license requires. Files may have been changed in this fork; the git history shows every change and when it was made.

Third-party libraries used by the app are licensed under their own terms, which are listed in the acknowledgements in the app's settings.

### Name and branding

The original work states that, in accordance with section 7(e) of the GPL-3.0, the name "OutRun", the OutRun logo and the app icon are not licensed for modified or redistributed versions. This fork therefore uses its own name, a placeholder logo and a placeholder app icon, and does not suggest any endorsement by, or affiliation with, the author of OutRun.
