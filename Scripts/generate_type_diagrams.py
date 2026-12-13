#!/usr/bin/env python3
"""Generates the type diagrams in docs/types from the Swift sources.

Every struct, class, enum, actor and protocol is listed with its stored properties (or cases), the
protocols it conforms to and the first sentence of its documentation comment. Types are grouped by
area (a feature folder of the app, the widgets, or a folder of the core package), and each area gets
a Mermaid class diagram, which GitHub renders directly:

- `A --> B : name` means A holds a B in its property `name` (or reads it from the environment),
- `A ..|> P` means A conforms to the protocol P declared in this project,
- `A *-- B` means B is declared inside A.

Types from other areas that a diagram refers to are drawn without members and labelled with their area.

Run from the repository root after changing the code:

    python3 Scripts/generate_type_diagrams.py

It only reads the sources and uses the standard library. The parsing is deliberately simple (it does
not understand Swift fully), which is enough for diagrams but not for anything that has to be exact.
"""

from __future__ import annotations

import re
import sys
from dataclasses import dataclass, field
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUTPUT = ROOT / "docs" / "types"

# (area id, title, source folder, description) in the order they appear in the index.
AREAS = [
    ("app", "App entry", "App", "The app's entry point and the parts of the app not in a feature folder."),
    ("main", "Main screen", "App/Features/Main", "The tab view, the workouts tab and the recording bubble."),
    ("dashboard", "Dashboard", "App/Features/Dashboard", "The dashboard with its widgets, the distance calendar and the routes map."),
    ("calendar", "Calendar", "App/Features/Calendar", "The calendar of workouts and the list of workouts on a day."),
    ("recording", "Recording", "App/Features/Recording", "Recording a workout."),
    ("workout-detail", "Workout detail", "App/Features/WorkoutDetail", "The details of a workout."),
    ("workout-edit", "Workout editing", "App/Features/WorkoutEdit", "Editing a workout and adding one manually."),
    ("workout-map", "Workout map", "App/Features/WorkoutMap", "The full-screen map of a workout's route."),
    ("workout-share", "Workout images", "App/Features/WorkoutShare", "Sharing a workout as an image."),
    ("rowing-scan", "Rowing machine scan", "App/Features/RowingScan", "Adding an indoor rowing workout from a photo of the rowing machine's monitor."),
    ("strength-training", "Strength training", "App/Features/StrengthTraining", "Entering and showing the exercises, sets, repetitions and weights of a gym workout."),
    ("settings", "Settings", "App/Features/Settings", "The settings and their pages, including backups, Apple Health and units."),
    ("setup", "Setup", "App/Features/Setup", "The setup shown on first launch."),
    ("legal", "Legal documents", "App/Features/Legal", "The terms, privacy policy and about page."),
    ("legacy", "Legacy migration", "App/Features/Legacy", "Reading the data of the app's first major version and converting it."),
    ("permissions", "Permissions", "App/Features/Permissions", "Asking for and showing the status of permissions."),
    ("other-features", "Other features", "App/Features", "Live Activities, log export and the donation prompt."),
    ("shared-extensions", "Shared extensions", "App/Shared/Extensions", "Extensions of system types used across the app."),
    ("shared-views", "Shared views", "App/Shared/Views", "Views, charts, modifiers and styles used across the app."),
    ("shared-helpers", "Shared helpers", "App/Shared/Helpers", "Small helpers used across the app."),
    ("widgets", "Widgets", "Widgets", "The widget extension with the workout Live Activity."),
    ("core-model", "Core: model", "JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Model", "The SwiftData model, its schema versions and the raw (codable) forms of the data."),
    ("core-data", "Core: database", "JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Data", "Reading and writing the database."),
    ("core-recording", "Core: recording", "JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Recording", "Recording a workout with location and altitude data."),
    ("core-sync", "Core: sync", "JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Sync", "Syncing workouts with other services such as Apple Health."),
    ("core-statistics", "Core: statistics", "JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Statistics", "Metrics, impact estimation and grouping of workouts."),
    ("core-preferences", "Core: preferences", "JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/UserPreferences", "The user's preferences."),
    ("core-views", "Core: views", "JoesWorkoutAppCore/Sources/JoesWorkoutAppCore/Views", "Views shared by the app and the widgets."),
    ("core", "Core", "JoesWorkoutAppCore/Sources/JoesWorkoutAppCore", "The core package's entry point, configuration and helpers."),
]

MAX_MEMBERS = 14

KINDS = ("struct", "class", "enum", "actor", "protocol")
DECLARATION = re.compile(
    r"^[ \t]*(?:@[\w.]+(?:\([^)\n]*\))?\s+)*"
    r"(?:(?:public|private|fileprivate|internal|open|final|indirect|nonisolated|package)\s+)*"
    r"(struct|class|enum|actor|protocol|extension)\s+([\w.]+)(\s*<[^>{]*>)?\s*"
    r"(?::\s*([^{]+?))?\s*(?:where\s[^{]*)?\{",
    re.MULTILINE,
)
MODIFIERS = r"(?:(?:public|private|fileprivate|internal|open|static|class|nonisolated|lazy|weak|unowned|final|override|package|(?:private|public|internal|fileprivate|package)\(set\))\s+)*"
PROPERTY = re.compile(
    r"^[ \t]*((?:@[\w.]+(?:\([^)\n]*\))?\s+)*)" + MODIFIERS + r"(let|var)\s+(\w+)\s*(?::\s*([^={\n]+))?",
    re.MULTILINE,
)
CASE = re.compile(r"^[ \t]*(?:indirect\s+)?case\s+([^\n]+)", re.MULTILINE)
ENVIRONMENT = re.compile(r"@Environment\((\w+)\.self\)")
IDENTIFIER = re.compile(r"\b[A-Z]\w*(?:\.[A-Z]\w*)*")


@dataclass
class TypeInfo:
    name: str  # dotted for nested types
    kind: str
    area: str
    file: Path
    doc: str
    conformances: list[str] = field(default_factory=list)
    members: list[str] = field(default_factory=list)
    references: list[tuple[str, str]] = field(default_factory=list)  # (property name, type expression)
    parent: str | None = None

    @property
    def simple_name(self) -> str:
        return self.name.split(".")[-1]

    @property
    def node_id(self) -> str:
        return self.name.replace(".", "_")


def blank_comments_and_strings(text: str) -> str:
    """Replaces comments and string literals with spaces, keeping every character's position and the line breaks."""
    out = list(text)
    i, n = 0, len(text)

    def blank(start: int, end: int) -> None:
        for k in range(start, end):
            if out[k] != "\n":
                out[k] = " "

    while i < n:
        if text.startswith("//", i):
            end = text.find("\n", i)
            end = n if end == -1 else end
            blank(i, end)
            i = end
        elif text.startswith("/*", i):
            end = text.find("*/", i + 2)
            end = n if end == -1 else end + 2
            blank(i, end)
            i = end
        elif text.startswith('"""', i):
            end = text.find('"""', i + 3)
            end = n if end == -1 else end + 3
            blank(i + 1, end - 1)
            i = end
        elif text[i] == '"':
            j = i + 1
            depth = 0  # parentheses of string interpolations
            while j < n and text[j] != "\n":
                if text[j] == "\\" and j + 1 < n:
                    if text[j + 1] == "(":
                        depth += 1
                    j += 2
                    continue
                if depth and text[j] == "(":
                    depth += 1
                elif depth and text[j] == ")":
                    depth -= 1
                elif not depth and text[j] == '"':
                    break
                j += 1
            blank(i + 1, j)
            i = j + 1
        else:
            i += 1
    return "".join(out)


def matching_braces(text: str) -> dict[int, int]:
    """Maps the position of each opening brace to the position of its closing one."""
    stack, pairs = [], {}
    for i, c in enumerate(text):
        if c == "{":
            stack.append(i)
        elif c == "}" and stack:
            pairs[stack.pop()] = i
    return pairs


def doc_comment(original: str, position: int) -> str:
    """The first sentence of the `///` comment above the declaration at `position`."""
    lines = original[:position].split("\n")
    lines.pop()  # the declaration's own line
    collected = []
    while lines:
        line = lines.pop().strip()
        if line.startswith("///"):
            collected.insert(0, line[3:].strip())
        elif line.startswith("@") or line.startswith("#"):
            continue  # attributes and compiler directives between the comment and the declaration
        else:
            break
    text = " ".join(part for part in collected if part and not part.startswith("-"))
    text = re.sub(r"``([^`]+)``", r"\1", text)
    sentence = re.split(r"(?<=[.!?])\s", text, maxsplit=1)[0]
    return sentence


def area_for(path: Path) -> str:
    relative = path.relative_to(ROOT).as_posix()
    best, best_length = None, -1
    for area_id, _, folder, _ in AREAS:
        if (relative.startswith(folder + "/")) and len(folder) > best_length:
            best, best_length = area_id, len(folder)
    return best or "app"


def clean_type(expression: str) -> str:
    expression = " ".join(expression.split())
    return expression.strip().rstrip(",")


def parse(path: Path, types: dict[str, TypeInfo], extensions: list[tuple[str, list[str], Path]]) -> None:
    original = path.read_text(encoding="utf-8")
    text = blank_comments_and_strings(original)
    pairs = matching_braces(text)
    # (body start, body end, type name) of every type and extension in the file
    bodies: list[tuple[int, int, str | None]] = []
    for match in DECLARATION.finditer(text):
        kind, name, _, conformance_text = match.groups()
        brace = match.end() - 1
        end = pairs.get(brace, len(text))
        conformances = [clean_type(c) for c in (conformance_text or "").split(",") if c.strip()]
        conformances = [c.split("<")[0].strip() for c in conformances if c]
        if kind == "extension":
            extensions.append((name, conformances, path))
            bodies.append((brace, end, None))
            continue
        outer = [b for b in bodies if b[0] < brace < b[1]]
        parent = outer[-1][2] if outer else None
        full_name = f"{parent}.{name}" if parent else name
        if outer and outer[-1][2] is None:
            # a type declared in an extension: name it after the extended type
            extended = next((e[0] for e in reversed(extensions) if e[2] == path), None)
            if extended:
                full_name, parent = f"{extended}.{name}", extended
        info = TypeInfo(full_name, kind, area_for(path), path, doc_comment(original, match.start()), conformances, parent=parent)
        types[full_name] = info
        bodies.append((brace, end, full_name))

    def owner(position: int) -> TypeInfo | None:
        """The type whose body directly contains `position`, outside any function or nested body."""
        containing = [b for b in bodies if b[0] < position < b[1]]
        if not containing:
            return None
        innermost = containing[-1]
        if innermost[2] is None:
            return None
        depth_inside = text.count("{", innermost[0] + 1, position) - text.count("}", innermost[0] + 1, position)
        return types[innermost[2]] if depth_inside == 0 else None

    for match in PROPERTY.finditer(text):
        info = owner(match.start(2))
        if info is None:
            continue
        attributes, _, name, type_expression = match.groups()
        environment = ENVIRONMENT.search(attributes or "")
        if environment and not type_expression:
            type_expression = environment.group(1)
        if type_expression:
            type_expression = clean_type(type_expression)
            if type_expression.startswith("some "):
                continue  # parts of a view's body, not state
            info.members.append(f"{name}: {type_expression}")
            info.references.append((name, type_expression))
        else:
            info.members.append(name)
    for match in CASE.finditer(text):
        info = owner(match.start())
        if info is None or info.kind != "enum":
            continue
        for case in re.split(r",\s*(?![^(]*\))", match.group(1)):
            case = case.split("=")[0].strip()
            if case:
                info.members.append(f"case {case}")


def mermaid_text(text: str) -> str:
    """Escapes what Mermaid's class diagrams can't show as is."""
    # parentheses would make Mermaid draw a property with a closure type as a method
    text = text.replace("->", "→").replace("(", "❨").replace(")", "❩").replace("<", "~").replace(">", "~")
    text = text.replace('"', "'").replace("`", "'").replace("{", "❨").replace("}", "❩")
    return text


def resolve(name: str, area: str, by_simple_name: dict[str, list[TypeInfo]]) -> TypeInfo | None:
    exact = [t for candidates in by_simple_name.values() for t in candidates if t.name == name]
    if exact:
        return exact[0]
    candidates = by_simple_name.get(name.split(".")[-1], [])
    if not candidates:
        return None
    same_area = [c for c in candidates if c.area == area]
    return (same_area or candidates)[0]


def area_title(area_id: str) -> str:
    return next(title for a, title, _, _ in AREAS if a == area_id)


def render_area(area_id: str, title: str, description: str, types: list[TypeInfo], by_simple_name: dict[str, list[TypeInfo]]) -> str:
    lines = [f"# {title}", "", description, "", "[← All areas](README.md)", ""]
    if not types:
        return "\n".join(lines + ["No types are declared in this area.", ""])

    nodes: dict[str, TypeInfo] = {t.node_id: t for t in types}
    stubs: dict[str, TypeInfo] = {}
    edges: list[str] = []
    seen_edges: set[tuple[str, str, str]] = set()

    def add_edge(source: TypeInfo, target: TypeInfo, arrow: str, label: str = "") -> None:
        key = (source.node_id, target.node_id, arrow)
        if key in seen_edges or source.node_id == target.node_id:
            return
        seen_edges.add(key)
        if target.node_id not in nodes:
            stubs[target.node_id] = target
        edges.append(f"    {source.node_id} {arrow} {target.node_id}" + (f" : {mermaid_text(label)}" if label else ""))

    for info in types:
        for conformance in info.conformances:
            target = resolve(conformance, area_id, by_simple_name)
            if target and target.kind == "protocol":
                add_edge(info, target, "..|>")
            elif target and target.kind == "class" and info.kind == "class":
                add_edge(target, info, "<|--")
        for name, expression in info.references:
            for identifier in dict.fromkeys(IDENTIFIER.findall(expression)):
                target = resolve(identifier, area_id, by_simple_name)
                if target:
                    add_edge(info, target, "-->", name)
        if info.parent:
            parent = next((t for t in types if t.name == info.parent), None) or resolve(info.parent, area_id, by_simple_name)
            if parent:
                add_edge(parent, info, "*--")

    diagram = ["```mermaid", "classDiagram", "    direction LR"]
    for info in types:
        diagram.append(f'    class {info.node_id}["{info.name}"] {{')
        diagram.append(f"        <<{info.kind}>>")
        members = info.members[:MAX_MEMBERS]
        for member in members:
            diagram.append(f"        {mermaid_text(member)}")
        if len(info.members) > MAX_MEMBERS:
            diagram.append(f"        … {len(info.members) - MAX_MEMBERS} more")
        diagram.append("    }")
    for stub in stubs.values():
        diagram.append(f'    class {stub.node_id}["{stub.name}"] {{')
        diagram.append(f"        <<{mermaid_text(area_title(stub.area))}>>")
        diagram.append("    }")
    diagram.extend(edges)
    diagram.append("```")
    lines.extend(diagram)

    lines += ["", "| Type | Kind | Conforms to | Description |", "| --- | --- | --- | --- |"]
    for info in types:
        source = info.file.relative_to(ROOT).as_posix()
        link = f"[`{info.name}`](../../{source})"
        conforms = ", ".join(info.conformances) or "–"
        doc = info.doc.replace("|", "\\|") or "–"
        lines.append(f"| {link} | {info.kind} | {conforms} | {doc} |")
    lines.append("")
    return "\n".join(lines)


def main() -> int:
    sources = sorted(p for folder in ("App", "Widgets", "JoesWorkoutAppCore/Sources/JoesWorkoutAppCore") for p in (ROOT / folder).rglob("*.swift"))
    types: dict[str, TypeInfo] = {}
    extensions: list[tuple[str, list[str], Path]] = []
    for path in sources:
        parse(path, types, extensions)

    by_simple_name: dict[str, list[TypeInfo]] = {}
    for info in types.values():
        by_simple_name.setdefault(info.simple_name, []).append(info)
    # conformances added in extensions, e.g. `extension Workout: WorkoutProtocol`
    for name, conformances, _ in extensions:
        info = types.get(name) or (by_simple_name.get(name.split(".")[-1]) or [None])[0]
        if info:
            for conformance in conformances:
                if conformance not in info.conformances:
                    info.conformances.append(conformance)

    OUTPUT.mkdir(parents=True, exist_ok=True)
    for old in OUTPUT.glob("*.md"):
        old.unlink()
    index = [
        "# Types",
        "",
        "Every struct, class, enum, actor and protocol in the app, the widgets and the core package, grouped by area. Each page",
        "has a class diagram and a table with each type's description.",
        "",
        "In the diagrams, `A --> B : name` means A holds a B in its property `name` (or reads it from the environment),",
        "`A ..|> P` means A conforms to the protocol P, `A <|-- B` means B subclasses A and `A *-- B` means B is declared inside A.",
        "Types from other areas are drawn without members and labelled with their area.",
        "",
        "These pages are generated by [`Scripts/generate_type_diagrams.py`](../../Scripts/generate_type_diagrams.py); run it",
        "again after changing the code instead of editing them by hand.",
        "",
        "| Area | Types | Description |",
        "| --- | --- | --- |",
    ]
    for area_id, title, _, description in AREAS:
        area_types = sorted((t for t in types.values() if t.area == area_id), key=lambda t: t.name.lower())
        (OUTPUT / f"{area_id}.md").write_text(render_area(area_id, title, description, area_types, by_simple_name), encoding="utf-8")
        index.append(f"| [{title}]({area_id}.md) | {len(area_types)} | {description} |")
    index.append("")
    (OUTPUT / "README.md").write_text("\n".join(index), encoding="utf-8")
    print(f"{len(types)} types in {len(AREAS)} areas written to {OUTPUT.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
