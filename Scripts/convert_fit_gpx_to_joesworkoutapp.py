#!/usr/bin/env python3
"""
Convert a folder of workout exports (.fit and/or .gpx, one pair per workout)
into a joe's workout app backup archive that can be imported from
Settings → Backup → Import.

Files belonging to the same workout share a name stem, e.g.

    2025-02-27_17.08.00-running.fit
    2025-02-27_17.08.00-running.gpx

Data taken from the FIT file: sport, start/end time, distance, energy,
step/stroke count, heart rate samples, pauses and laps (whatever the file
contains). Data taken from the GPX file: the GPS route with elevation (and
heart rate, if present). Either file alone is enough to produce a workout.

The output is a ZIP archive holding one JSON file per workout in the app's own
backup format. Workout ids are derived from the file names, so importing the
same archive twice does not create duplicates.

Usage:
    python3 convert_fit_gpx_to_joesworkoutapp.py <input_dir> <output.zip>

Only the Python standard library is required.
"""

from __future__ import annotations

import argparse
import json
import math
import re
import struct
import sys
import uuid
import xml.etree.ElementTree as ET
import zipfile
from dataclasses import dataclass, field
from datetime import datetime, timedelta, timezone
from pathlib import Path

# --------------------------------------------------------------------------------------------------
# joe's workout app model constants
# --------------------------------------------------------------------------------------------------

# Raw values of the app's `WorkoutType`.
APP_TYPES = (
    "running", "walking", "cycling", "skating", "hiking",
    "downhill_skiing", "cross_country_skiing", "indoor_rowing", "pool_swimming",
)

# Types whose `repetitions` are steps (the app's `RepetitionKind.steps`).
STEP_TYPES = {"running", "walking", "hiking"}
# Types whose `repetitions` are strokes / crank revolutions.
STROKE_TYPES = {"indoor_rowing", "pool_swimming", "cycling"}

JOULES_PER_KCAL = 4184.0
ID_NAMESPACE = uuid.UUID("5b0c7d1e-2f61-4f0a-9a57-6f7574727566")  # fixed, makes ids reproducible

# --------------------------------------------------------------------------------------------------
# Sport mapping
# --------------------------------------------------------------------------------------------------

# FIT `sport` enum → joe's workout app type. Sub sports are handled in `app_type_from_fit`.
FIT_SPORTS = {
    1: "running",
    2: "cycling",
    5: "pool_swimming",            # joe's workout app only knows pool swimming
    11: "walking",
    12: "cross_country_skiing",
    13: "downhill_skiing",          # alpine skiing
    14: "downhill_skiing",          # snowboarding
    15: "indoor_rowing",            # rowing (joe's workout app only knows indoor rowing)
    17: "hiking",
    30: "skating",                  # inline skating
    33: "skating",                  # ice skating
}
FIT_SUB_SPORTS = {
    14: "indoor_rowing",
    15: "downhill_skiing",          # alpine skiing
    17: "pool_swimming",            # lap swimming
    18: "pool_swimming",            # open water
}

# Keywords in the file name (the part after the time stamp) → joe's workout app type.
NAME_KEYWORDS = [
    ("cross_country", "cross_country_skiing"), ("crosscountry", "cross_country_skiing"),
    ("nordic", "cross_country_skiing"), ("xc_ski", "cross_country_skiing"),
    ("downhill", "downhill_skiing"), ("alpine", "downhill_skiing"), ("snowboard", "downhill_skiing"),
    ("telemark", "downhill_skiing"), ("ski", "downhill_skiing"),
    ("rowing", "indoor_rowing"), ("row", "indoor_rowing"),
    ("swim", "pool_swimming"),
    ("trail_run", "running"), ("treadmill", "running"), ("run", "running"), ("jog", "running"),
    ("cycl", "cycling"), ("bik", "cycling"), ("ride", "cycling"), ("spinning", "cycling"),
    ("walk", "walking"), ("nordic_walking", "walking"),
    ("hik", "hiking"), ("trekking", "hiking"), ("mountaineering", "hiking"),
    ("skat", "skating"),
]


def app_type_from_name(stem: str) -> str | None:
    # 2025-02-27_17.08.00-running → "running"
    match = re.match(r"^\d{4}-\d{2}-\d{2}_\d{2}\.\d{2}\.\d{2}-(.+)$", stem)
    sport = (match.group(1) if match else stem).lower().replace("-", "_").replace(" ", "_")
    if sport in APP_TYPES:
        return sport
    for keyword, app_type in NAME_KEYWORDS:
        if keyword in sport:
            return app_type
    return None


def app_type_from_fit(sport: int | None, sub_sport: int | None) -> str | None:
    if sub_sport in FIT_SUB_SPORTS and sport in (4, 5, 13, 15, None):
        return FIT_SUB_SPORTS[sub_sport]
    return FIT_SPORTS.get(sport) if sport is not None else None


# --------------------------------------------------------------------------------------------------
# Minimal FIT decoder (only the messages and fields needed here)
# --------------------------------------------------------------------------------------------------

FIT_EPOCH = datetime(1989, 12, 31, tzinfo=timezone.utc)

# base type number → (struct format, size, invalid value)
FIT_BASE_TYPES = {
    0: ("B", 1, 0xFF), 1: ("b", 1, 0x7F), 2: ("B", 1, 0xFF), 3: ("h", 2, 0x7FFF),
    4: ("H", 2, 0xFFFF), 5: ("i", 4, 0x7FFFFFFF), 6: ("I", 4, 0xFFFFFFFF), 7: (None, 1, None),
    8: ("f", 4, None), 9: ("d", 8, None), 10: ("B", 1, 0x00), 11: ("H", 2, 0x0000),
    12: ("I", 4, 0x00000000), 13: ("B", 1, 0xFF), 14: ("q", 8, 0x7FFFFFFFFFFFFFFF),
    15: ("Q", 8, 0xFFFFFFFFFFFFFFFF), 16: ("Q", 8, 0x0000000000000000),
}

# Global message numbers we care about.
MSG_FILE_ID, MSG_SPORT, MSG_SESSION, MSG_LAP, MSG_RECORD, MSG_EVENT = 0, 12, 18, 19, 20, 21
WANTED_MESSAGES = {MSG_FILE_ID, MSG_SPORT, MSG_SESSION, MSG_LAP, MSG_RECORD, MSG_EVENT}
FIELD_TIMESTAMP = 253


class FitError(Exception):
    pass


def fit_time(value: int | None) -> datetime | None:
    return None if value is None else FIT_EPOCH + timedelta(seconds=value)


def read_fit(path: Path) -> dict[int, list[dict[int, object]]]:
    """Returns the wanted messages as {global message number: [{field number: raw value}]}."""
    data = path.read_bytes()
    messages: dict[int, list[dict[int, object]]] = {number: [] for number in WANTED_MESSAGES}
    offset = 0
    # A FIT file may consist of several chained FIT files.
    while offset + 12 <= len(data):
        header_size = data[offset]
        if header_size not in (12, 14) or data[offset + 8:offset + 12] != b".FIT":
            if offset == 0:
                raise FitError("not a FIT file")
            break
        data_size = struct.unpack_from("<I", data, offset + 4)[0]
        position = offset + header_size
        end = min(position + data_size, len(data))
        definitions: dict[int, tuple] = {}
        last_timestamp = 0
        while position < end:
            record_header = data[position]
            position += 1
            if record_header & 0x80:  # compressed timestamp header
                local_type = (record_header >> 5) & 0x03
                time_offset = record_header & 0x1F
                if time_offset >= (last_timestamp & 0x1F):
                    last_timestamp = (last_timestamp & ~0x1F) + time_offset
                else:
                    last_timestamp = (last_timestamp & ~0x1F) + time_offset + 0x20
                compressed_timestamp = last_timestamp
            elif record_header & 0x40:  # definition message
                local_type = record_header & 0x0F
                has_developer_data = bool(record_header & 0x20)
                endian = ">" if data[position + 1] == 1 else "<"
                global_number = struct.unpack_from(endian + "H", data, position + 2)[0]
                field_count = data[position + 4]
                position += 5
                fields = []
                for _ in range(field_count):
                    fields.append((data[position], data[position + 1], data[position + 2] & 0x1F))
                    position += 3
                developer_size = 0
                if has_developer_data:
                    developer_count = data[position]
                    position += 1
                    for _ in range(developer_count):
                        developer_size += data[position + 1]
                        position += 3
                definitions[local_type] = (global_number, endian, fields, developer_size)
                continue
            else:
                local_type = record_header & 0x0F
                compressed_timestamp = None

            if local_type not in definitions:
                raise FitError(f"data message without definition at byte {position - 1}")
            global_number, endian, fields, developer_size = definitions[local_type]
            message: dict[int, object] = {}
            for number, size, base_type in fields:
                raw = data[position:position + size]
                position += size
                if global_number not in WANTED_MESSAGES:
                    continue
                value = decode_fit_value(raw, base_type, endian)
                if value is not None:
                    message[number] = value
                    if number == FIELD_TIMESTAMP and isinstance(value, int):
                        last_timestamp = value
            position += developer_size
            if global_number in WANTED_MESSAGES:
                if compressed_timestamp is not None and FIELD_TIMESTAMP not in message:
                    message[FIELD_TIMESTAMP] = compressed_timestamp
                messages[global_number].append(message)
        offset = offset + header_size + data_size + 2  # skip the file CRC
    return messages


def decode_fit_value(raw: bytes, base_type: int, endian: str):
    fmt, size, invalid = FIT_BASE_TYPES.get(base_type, (None, 1, None))
    if base_type == 7:
        text = raw.split(b"\0", 1)[0].decode("utf-8", errors="replace")
        return text or None
    if fmt is None or len(raw) != size:  # arrays and unknown types are not needed here
        return None
    value = struct.unpack(endian + fmt, raw)[0]
    if base_type in (8, 9):
        return None if math.isnan(value) or math.isinf(value) else value
    return None if value == invalid else value


# --------------------------------------------------------------------------------------------------
# GPX reader
# --------------------------------------------------------------------------------------------------

@dataclass
class TrackPoint:
    time: datetime
    latitude: float
    longitude: float
    altitude: float | None = None
    speed: float | None = None
    heart_rate: int | None = None


def parse_iso_time(text: str) -> datetime | None:
    text = text.strip()
    if text.endswith("Z"):
        text = text[:-1] + "+00:00"
    try:
        value = datetime.fromisoformat(text)
    except ValueError:
        return None
    return value if value.tzinfo else value.replace(tzinfo=timezone.utc)


def local_name(tag: str) -> str:
    return tag.rsplit("}", 1)[-1]


def read_gpx(path: Path) -> tuple[list[TrackPoint], str | None]:
    """Returns the track points and the track's type, if given."""
    root = ET.parse(path).getroot()
    points: list[TrackPoint] = []
    track_type = None
    for element in root.iter():
        name = local_name(element.tag)
        if name == "type" and track_type is None and element.text:
            track_type = element.text.strip()
        if name not in ("trkpt", "rtept"):
            continue
        try:
            latitude = float(element.get("lat"))
            longitude = float(element.get("lon"))
        except (TypeError, ValueError):
            continue
        point_time = altitude = speed = heart_rate = None
        for child in element.iter():
            child_name = local_name(child.tag)
            text = (child.text or "").strip()
            if not text:
                continue
            try:
                if child_name == "time":
                    point_time = parse_iso_time(text)
                elif child_name == "ele":
                    altitude = float(text)
                elif child_name == "speed":
                    speed = float(text)
                elif child_name in ("hr", "heartrate"):
                    heart_rate = int(float(text))
            except ValueError:
                pass
        if point_time is not None:
            points.append(TrackPoint(point_time, latitude, longitude, altitude, speed, heart_rate))
    return points, track_type


# --------------------------------------------------------------------------------------------------
# Workout assembly
# --------------------------------------------------------------------------------------------------

@dataclass
class Workout:
    stem: str
    type: str
    start: datetime
    end: datetime
    distance: float
    energy: float | None = None
    repetitions: int | None = None
    created: datetime | None = None
    route: list[TrackPoint] = field(default_factory=list)
    heart_rates: list[tuple[datetime, int]] = field(default_factory=list)
    pauses: list[tuple[datetime, datetime, bool]] = field(default_factory=list)
    laps: list[datetime] = field(default_factory=list)


def haversine(a: TrackPoint, b: TrackPoint) -> float:
    radius = 6_371_008.8
    phi1, phi2 = math.radians(a.latitude), math.radians(b.latitude)
    d_phi = phi2 - phi1
    d_lambda = math.radians(b.longitude - a.longitude)
    h = math.sin(d_phi / 2) ** 2 + math.cos(phi1) * math.cos(phi2) * math.sin(d_lambda / 2) ** 2
    return 2 * radius * math.asin(min(1.0, math.sqrt(h)))


def clean_route(points: list[TrackPoint]) -> list[TrackPoint]:
    """Sorts the points, drops duplicates and fills in missing speeds."""
    points = sorted(points, key=lambda point: point.time)
    unique: list[TrackPoint] = []
    for point in points:
        if unique and point.time <= unique[-1].time:
            continue
        unique.append(point)
    # Speed from the neighbouring points (≈ a few seconds window), which smooths GPS jitter.
    # Neighbours further than 15 s away (e.g. across a pause) are ignored.
    for index, point in enumerate(unique):
        if point.speed is not None:
            continue
        distance, seconds = 0.0, 0.0
        for neighbour in (unique[index - 1] if index > 0 else None,
                          unique[index + 1] if index + 1 < len(unique) else None):
            if neighbour is None:
                continue
            gap = abs((neighbour.time - point.time).total_seconds())
            if gap <= 15:
                distance += haversine(neighbour, point)
                seconds += gap
        if seconds > 0:
            point.speed = distance / seconds
    return unique


def infer_pauses(points: list[TrackPoint], paused_seconds: float) -> list[tuple[datetime, datetime, bool]]:
    """
    Some apps (e.g. Sports Tracker) do not write pause events but simply stop logging GPS points while
    auto-paused. Picks the largest gaps in the route until they account for the paused time.
    """
    gaps = sorted(
        ((current.time - previous.time).total_seconds(), previous.time, current.time)
        for previous, current in zip(points, points[1:])
    )
    pauses: list[tuple[datetime, datetime, bool]] = []
    covered = 0.0
    while gaps and covered < paused_seconds - 5:
        seconds, start, end = gaps.pop()
        if seconds < 10:
            break
        pauses.append((start, end, False))
        covered += seconds
    return sorted(pauses)


def route_distance(points: list[TrackPoint], pauses: list[tuple[datetime, datetime, bool]]) -> float:
    total = 0.0
    for previous, current in zip(points, points[1:]):
        if any(start <= previous.time and current.time <= end for start, end, _ in pauses):
            continue
        total += haversine(previous, current)
    return total


def build_workout(stem: str, fit_path: Path | None, gpx_path: Path | None) -> Workout:
    session: dict[int, object] = {}
    sport_message: dict[int, object] = {}
    file_id: dict[int, object] = {}
    fit_points: list[TrackPoint] = []
    heart_rates: list[tuple[datetime, int]] = []
    pauses: list[tuple[datetime, datetime, bool]] = []
    laps: list[datetime] = []
    warnings: list[str] = []

    if fit_path is not None:
        messages = read_fit(fit_path)
        sessions = messages[MSG_SESSION]
        if len(sessions) > 1:
            warnings.append(f"{len(sessions)} sessions in FIT file, only the first one is used")
        session = sessions[0] if sessions else {}
        sport_message = messages[MSG_SPORT][0] if messages[MSG_SPORT] else {}
        file_id = messages[MSG_FILE_ID][0] if messages[MSG_FILE_ID] else {}

        for record in messages[MSG_RECORD]:
            timestamp = fit_time(record.get(FIELD_TIMESTAMP))
            if timestamp is None:
                continue
            heart_rate = record.get(3)
            if heart_rate:
                heart_rates.append((timestamp, int(heart_rate)))
            latitude, longitude = record.get(0), record.get(1)
            if latitude is not None and longitude is not None:
                altitude = record.get(78, record.get(2))
                speed = record.get(73, record.get(6))
                fit_points.append(TrackPoint(
                    time=timestamp,
                    latitude=latitude * 180 / 2 ** 31,
                    longitude=longitude * 180 / 2 ** 31,
                    altitude=None if altitude is None else altitude / 5 - 500,
                    speed=None if speed is None else speed / 1000,
                ))

        # Timer stop → start pairs are pauses.
        stop: tuple[datetime, bool] | None = None
        for event in messages[MSG_EVENT]:
            if event.get(0) != 0:  # only timer events
                continue
            timestamp = fit_time(event.get(FIELD_TIMESTAMP))
            event_type = event.get(1)
            if timestamp is None:
                continue
            if event_type in (1, 4, 8, 9):  # stop, stop_all, stop_disable, stop_disable_all
                stop = (timestamp, event.get(3, 0) == 0)  # timer_trigger 0 == manual
            elif event_type == 0 and stop is not None:  # start
                if timestamp > stop[0]:
                    pauses.append((stop[0], timestamp, stop[1]))
                stop = None

        lap_ends = sorted(t for t in (fit_time(lap.get(FIELD_TIMESTAMP)) for lap in messages[MSG_LAP]) if t)
        laps = lap_ends[:-1]  # the last lap ends with the workout

    gpx_points: list[TrackPoint] = []
    gpx_type = None
    if gpx_path is not None:
        gpx_points, gpx_type = read_gpx(gpx_path)
        heart_rates = heart_rates or [(p.time, p.heart_rate) for p in gpx_points if p.heart_rate]

    # Prefer the GPX route; fall back to positions recorded in the FIT file.
    route = clean_route(gpx_points or fit_points)

    if not pauses and route and session.get(7) is not None and session.get(8) is not None:
        paused_seconds = (session[7] - session[8]) / 1000  # total elapsed time - total timer time
        if paused_seconds >= 10:
            pauses = infer_pauses(route, paused_seconds)

    workout_type = (
        app_type_from_fit(session.get(5, sport_message.get(0)), session.get(6, sport_message.get(1)))
        or app_type_from_name(stem)
        or (app_type_from_name(gpx_type) if gpx_type else None)
    )
    if workout_type is None:
        raise ValueError("unknown sport")

    start = fit_time(session.get(2)) or (route[0].time if route else None) or time_from_name(stem)
    if start is None:
        raise ValueError("no start time")
    elapsed = session.get(7)
    if elapsed is not None:
        end = start + timedelta(seconds=elapsed / 1000)
    elif session.get(FIELD_TIMESTAMP) is not None:
        end = fit_time(session[FIELD_TIMESTAMP])
    elif route:
        end = route[-1].time
    else:
        raise ValueError("no end time")

    distance = session.get(9)
    distance = distance / 100 if distance is not None else route_distance(route, pauses)

    calories = session.get(11)
    energy = calories * JOULES_PER_KCAL if calories else None

    cycles = session.get(10)
    repetitions = None
    if cycles:
        if workout_type in STEP_TYPES:
            repetitions = int(cycles) * 2  # FIT counts strides (one foot), joe's workout app counts steps
        elif workout_type in STROKE_TYPES:
            repetitions = int(cycles)

    for warning in warnings:
        print(f"  warning ({stem}): {warning}", file=sys.stderr)

    return Workout(
        stem=stem,
        type=workout_type,
        start=start,
        end=max(end, start),
        distance=distance,
        energy=energy,
        repetitions=repetitions,
        created=fit_time(file_id.get(4)),
        route=route,
        heart_rates=sorted(set(heart_rates)),
        pauses=sorted(pauses),
        laps=laps,
    )


def time_from_name(stem: str) -> datetime | None:
    match = re.match(r"^(\d{4}-\d{2}-\d{2})_(\d{2})\.(\d{2})\.(\d{2})", stem)
    if not match:
        return None
    day, hour, minute, second = match.groups()
    return datetime.fromisoformat(f"{day}T{hour}:{minute}:{second}").replace(tzinfo=timezone.utc)


# --------------------------------------------------------------------------------------------------
# joe's workout app JSON
# --------------------------------------------------------------------------------------------------

def app_date(value: datetime) -> str:
    # Matches `Date.ISO8601FormatStyle(includingFractionalSeconds: true)`.
    value = value.astimezone(timezone.utc)
    return value.strftime("%Y-%m-%dT%H:%M:%S.") + f"{value.microsecond // 1000:03d}Z"


def workout_id(stem: str) -> str:
    return str(uuid.uuid5(ID_NAMESPACE, stem)).upper()


def to_app_json(workout: Workout) -> dict:
    edited = workout.created or workout.end
    result = {
        "id": workout_id(workout.stem),
        "type": workout.type,
        "distance": round(workout.distance, 2),
        "startDate": app_date(workout.start),
        "endDate": app_date(workout.end),
        "isRace": False,
        "creationDate": app_date(edited),
        "lastEditDate": app_date(edited),
        "source": "imported",
        "heartRates": [
            {"heartRate": max(0, min(255, rate)), "timestamp": app_date(time)}
            for time, rate in workout.heart_rates
        ],
        "route": [
            {
                "timestamp": app_date(point.time),
                "latitude": round(point.latitude, 7),
                "longitude": round(point.longitude, 7),
                "altitude": round(point.altitude, 2) if point.altitude is not None else 0,
                # The accuracy is unknown; a positive vertical accuracy marks the altitude as valid.
                "horizontalAccuracy": 0,
                "verticalAccuracy": 10 if point.altitude is not None else 0,
                "speed": round(point.speed, 3) if point.speed is not None else -1,
            }
            for point in workout.route
        ],
        "pauses": [
            {"startDate": app_date(start), "endDate": app_date(end), "userInitiated": manual}
            for start, end, manual in workout.pauses
        ],
        "events": [{"type": 0, "timestamp": app_date(time)} for time in workout.laps],  # 0 == lap
        "serviceMappings": [],
    }
    if workout.energy is not None:
        result["energy"] = round(workout.energy, 1)
    if workout.repetitions is not None:
        result["repetitions"] = workout.repetitions
    return result


# --------------------------------------------------------------------------------------------------
# Main
# --------------------------------------------------------------------------------------------------

def collect_files(input_dir: Path) -> dict[str, dict[str, Path]]:
    workouts: dict[str, dict[str, Path]] = {}
    for path in sorted(input_dir.rglob("*")):
        extension = path.suffix.lower()
        if path.is_file() and extension in (".fit", ".gpx") and not path.name.startswith("."):
            workouts.setdefault(path.stem, {})[extension] = path
    return workouts


def format_duration(seconds: float) -> str:
    seconds = int(round(seconds))
    return f"{seconds // 3600}:{seconds % 3600 // 60:02d}:{seconds % 60:02d}"


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Convert a folder of .fit/.gpx workouts into a joe's workout app backup archive (.zip).",
    )
    parser.add_argument("input_dir", type=Path, help="folder with the .fit and .gpx files")
    parser.add_argument("output", type=Path, help="joe's workout app import file to create (.zip)")
    parser.add_argument("-q", "--quiet", action="store_true", help="only print warnings and the summary")
    args = parser.parse_args()

    if not args.input_dir.is_dir():
        parser.error(f"{args.input_dir} is not a directory")
    output: Path = args.output
    if output.suffix.lower() != ".zip":
        output = output.with_name(output.name + ".zip")  # joe's workout app recognises archives by extension
        print(f"Note: joe's workout app imports .zip archives, writing to {output}", file=sys.stderr)

    files = collect_files(args.input_dir)
    if not files:
        print("No .fit or .gpx files found.", file=sys.stderr)
        return 1

    converted, failed = 0, []
    totals: dict[str, list[float]] = {}
    output.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(output, "w", compression=zipfile.ZIP_DEFLATED) as archive:
        for stem, paths in files.items():
            try:
                workout = build_workout(stem, paths.get(".fit"), paths.get(".gpx"))
            except Exception as error:  # noqa: BLE001 — keep converting the other workouts
                failed.append((stem, str(error)))
                print(f"  skipped {stem}: {error}", file=sys.stderr)
                continue
            document = to_app_json(workout)
            archive.writestr(document["id"] + ".json", json.dumps(document, separators=(",", ":")))
            converted += 1
            count, distance = totals.get(workout.type, [0, 0.0])
            totals[workout.type] = [count + 1, distance + workout.distance]
            if not args.quiet:
                print(
                    f"  {stem}: {workout.type}, {workout.distance / 1000:.2f} km, "
                    f"{format_duration((workout.end - workout.start).total_seconds())}, "
                    f"{len(workout.pauses)} pauses, "
                    f"{len(workout.route)} route points, {len(workout.heart_rates)} heart rates"
                )

    print(f"\nConverted {converted} workout(s) into {output}")
    for workout_type, (count, distance) in sorted(totals.items()):
        print(f"  {workout_type:<22} {int(count):>5} workouts  {distance / 1000:>10.1f} km")
    if failed:
        print(f"Skipped {len(failed)} workout(s), see messages above.")
    return 0 if converted else 1


if __name__ == "__main__":
    sys.exit(main())
