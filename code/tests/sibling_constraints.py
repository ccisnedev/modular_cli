"""A package is not released with a constraint that excludes a sibling's version.

A sibling is another package of this repository. The dependencies on siblings
are read from `dependencies` in each package's `dart/pubspec.yaml`, so a new
edge is checked without editing this file. Only Dart exists today; a package
that gains another language adds its manifest here.

Two rules, both on the versions in `.release-please-manifest.json`:

1. A package being released must not declare a constraint on a sibling that
   excludes the sibling's version.
2. A package being released must not get a version that the constraint of
   *any* in-repo dependent excludes, even a dependent that is not being
   released. This is how datajack fell behind: it asked for
   `modular_cli_sdk ^0.8.1` while the SDK reached 0.11. The dependent is
   released in the same Release PR by widening its constraint in a
   `fix(deps):` pull request first.

Usage, from the repository root:

    python code/tests/sibling_constraints.py --base origin/main   # packages whose version changes
    python code/tests/sibling_constraints.py                      # every package

With `--base`, only the edges that touch a package whose version in the
release-please manifest differs from `--base` are checked: on a Release PR, the
ones it releases; on any other pull request, none.

Exits non-zero, listing every violation, when either rule is broken.
"""

from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MANIFEST = ".release-please-manifest.json"

VERSION = re.compile(r"^(\d+)\.(\d+)\.(\d+)$")


@dataclass(frozen=True)
class Edge:
    package: str
    sibling: str
    constraint: str


def parse_version(text: str) -> tuple[int, int, int]:
    match = VERSION.match(text.strip())
    if not match:
        raise ValueError(f"not a plain x.y.z version: {text!r}")
    return int(match[1]), int(match[2]), int(match[3])


def caret_upper(lower: tuple[int, int, int]) -> tuple[int, int, int]:
    """The exclusive upper bound of `^lower`, with pub's 0.x rule."""
    major, minor, patch = lower
    if major > 0:
        return major + 1, 0, 0
    if minor > 0:
        return 0, minor + 1, 0
    return 0, 0, patch + 1


def admits(constraint: str, version: str) -> bool:
    """Whether a pub constraint admits `version`.

    Supports `^x.y.z`, an exact `x.y.z`, and space-separated comparators such
    as `>=0.11.0 <0.13.0`. Anything else is refused, so a constraint this gate
    cannot read fails loudly instead of passing.
    """
    target = parse_version(version)
    text = constraint.strip().strip("'\"")
    if text.startswith("^"):
        lower = parse_version(text[1:])
        return lower <= target < caret_upper(lower)
    if VERSION.match(text):
        return parse_version(text) == target
    comparators = re.findall(r"(>=|<=|>|<)\s*(\d+\.\d+\.\d+)", text)
    if comparators and re.fullmatch(r"(\s*(>=|<=|>|<)\s*\d+\.\d+\.\d+\s*)+", text):
        checks = {
            ">=": lambda v: target >= v,
            "<=": lambda v: target <= v,
            ">": lambda v: target > v,
            "<": lambda v: target < v,
        }
        return all(checks[op](parse_version(v)) for op, v in comparators)
    raise ValueError(f"constraint this gate cannot read: {constraint!r}")


def read_manifest(ref: str | None) -> dict[str, str]:
    if ref is None:
        return json.loads((ROOT / MANIFEST).read_text(encoding="utf-8"))
    shown = subprocess.run(
        ["git", "show", f"{ref}:{MANIFEST}"], cwd=ROOT, capture_output=True, text=True, check=True
    )
    return json.loads(shown.stdout)


def pubspec(package: Path) -> str:
    return (package / "dart" / "pubspec.yaml").read_text(encoding="utf-8")


def dart_name(package: Path) -> str:
    match = re.search(r"^name:\s*(\S+)", pubspec(package), re.MULTILINE)
    return match[1] if match else ""


def dart_dependencies(package: Path) -> dict[str, str]:
    """`name: constraint` entries of the top-level `dependencies:` block."""
    deps: dict[str, str] = {}
    inside = False
    for line in pubspec(package).splitlines():
        if re.match(r"^\S", line):
            inside = line.rstrip() == "dependencies:"
            continue
        entry = re.match(r"^  ([A-Za-z0-9_]+):\s*(.*?)\s*(?:#.*)?$", line)
        if inside and entry:
            deps[entry[1]] = entry[2]
    return deps


def edges(packages: dict[str, Path]) -> list[Edge]:
    by_name = {dart_name(package): path for path, package in packages.items()}
    found: list[Edge] = []
    for path, package in packages.items():
        for name, constraint in dart_dependencies(package).items():
            sibling = by_name.get(name)
            if sibling and sibling != path:
                found.append(Edge(path, sibling, constraint))
    return found


def check(found: list[Edge], manifest: dict[str, str], released: set[str]) -> tuple[list[str], list[str]]:
    """Check every edge that touches a released package; returns (ok lines, failures)."""
    oks: list[str] = []
    failures: list[str] = []
    for edge in found:
        dependent_released = edge.package in released
        sibling_released = edge.sibling in released
        if not (dependent_released or sibling_released):
            continue
        version = manifest[edge.sibling]
        line = f"{edge.package} -> {edge.sibling} {edge.constraint!r} vs {version}"
        try:
            ok = admits(edge.constraint, version)
        except ValueError as error:
            failures.append(f"{edge.package} -> {edge.sibling}: {error}")
            continue
        if ok:
            oks.append(line)
        elif sibling_released and not dependent_released:
            failures.append(
                f"{edge.sibling} is released as {version}, which {edge.package} excludes with its "
                f"constraint {edge.constraint!r}, and {edge.package} is not in this release. Widen the "
                f"constraint of {edge.package} in a `fix(deps):` pull request, so release-please "
                f"releases {edge.package} in the same Release PR as {edge.sibling} {version}."
            )
        else:
            failures.append(f"{line}: excluded")
    return oks, failures


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--base", help="git ref to compare the release-please manifest against")
    args = parser.parse_args()

    manifest = read_manifest(None)
    packages = {path: ROOT / path for path in manifest}
    released = set(packages)
    if args.base:
        before = read_manifest(args.base)
        released = {path for path, version in manifest.items() if before.get(path) != version}

    if released:
        print("Released: " + ", ".join(sorted(released)))

    oks, failures = check(edges(packages), manifest, released)
    for line in oks:
        print(f"ok    {line}")

    if not released:
        print("No package changes version against the base; nothing is being released.")
    if failures:
        print("\nA release would leave a package and its sibling incompatible:", file=sys.stderr)
        for failure in failures:
            print(f"  {failure}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
