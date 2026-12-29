#!/usr/bin/env python3
"""The one gate. Run before saying work is done; CI runs the same script.

    python tools/check.py

Finds Godot from the GODOT environment variable, then a git-ignored
`.godot-bin` file holding the path, then `godot` on PATH. Standard library only.
"""

from __future__ import annotations

import os
import pathlib
import re
import shutil
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

ROOT = pathlib.Path(__file__).resolve().parents[1]
MISSIONS = ROOT / ".agentic" / "missions"
SECTIONS = ["Goal", "Not included", "Acceptance", "Plan", "State"]
STATUS = re.compile(r"^Status: (draft|accepted|in progress|done|dropped)$", re.MULTILINE)
BOARD = re.compile(r"^Board: (https://github\.com/Jurzo/noname-rpg/issues/\d+)$", re.MULTILINE)
ACCEPTANCE = re.compile(r"^- P\d+: .*(?:\n  .*)*", re.MULTILINE)
# Godot can print these and still exit 0.
PROBLEM = re.compile(r"^\s*(?:\w+ )*(?:ERROR|WARNING):", re.MULTILINE)


def check_missions() -> list[str]:
    errors: list[str] = []
    seen: set[str] = set()
    for path in sorted(MISSIONS.glob("*.md")):
        if path.name == "TEMPLATE.md":
            continue
        name = re.fullmatch(r"(M-\d{4})-[a-z0-9-]+\.md", path.name)
        if not name:
            errors.append(f"{path.name}: name it M-NNNN-short-slug.md")
            continue
        if name[1] in seen:
            errors.append(f"{path.name}: id {name[1]} is used twice")
        seen.add(name[1])
        text = path.read_text(encoding="utf-8")
        if not STATUS.search(text):
            errors.append(f"{path.name}: needs 'Status: draft|accepted|in progress|done|dropped'")
        board = BOARD.search(text)
        if not board:
            errors.append(f"{path.name}: no board item, run python tools/board.py {name[1]}")
        elif board[1] in seen:
            errors.append(f"{path.name}: another mission has the same board item")
        else:
            seen.add(board[1])
        for section in SECTIONS:
            if f"\n## {section}\n" not in text:
                errors.append(f"{path.name}: missing section '## {section}'")
        items = ACCEPTANCE.findall(text)
        if not items:
            errors.append(f"{path.name}: needs at least one '- P1: ...' acceptance item")
        errors += [
            f"{path.name}: '{item.split(':')[0][2:]}' needs a 'Check:'"
            for item in items
            if "Check:" not in item
        ]
    return errors


def find_godot() -> str:
    local = ROOT / ".godot-bin"
    candidates = [
        os.environ.get("GODOT"),
        local.read_text(encoding="utf-8-sig").strip() if local.exists() else None,
        shutil.which("godot"),
    ]
    for candidate in candidates:
        if candidate:
            return candidate
    sys.exit("Godot not found: set GODOT, or put its path in .godot-bin")


def run(label: str, godot: str, *args: str) -> bool:
    command = [godot, "--headless", "--path", str(ROOT), *args]
    try:
        result = subprocess.run(
            command,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            encoding="utf-8",
            errors="replace",
            timeout=300,
        )
    except subprocess.TimeoutExpired:
        print(f"FAIL {label}: timed out\n", end="")
        return False
    ok = result.returncode == 0 and not PROBLEM.search(result.stdout)
    # One print per step, so that steps running side by side don't mix.
    print(f"ok   {label}\n" if ok else f"FAIL {label}\n{result.stdout}\n", end="")
    return ok


def main() -> int:
    mission_errors = check_missions()
    for error in mission_errors:
        print(f"FAIL missions: {error}")
    if not mission_errors:
        print("ok   missions")

    godot = find_godot()
    want = (ROOT / ".godot-version").read_text(encoding="utf-8").strip()
    have = subprocess.run([godot, "--version"], capture_output=True, text=True).stdout.strip()
    if not have.startswith(want.replace("-", ".") + "."):
        print(f"FAIL Godot version: want {want}, found {have or 'nothing'}")
        return 1

    # Import first and alone: it writes the cache that the later steps only read.
    results = [not mission_errors, run("import", godot, "--import")]
    steps = [
        ("tests", "--script", "res://tests/run_tests.gd"),
        ("start main scene", "--quit-after", "10"),
    ]
    for script in sorted(ROOT.rglob("*.gd")):
        relative = script.relative_to(ROOT).as_posix()
        # A worktree holds another branch, which its own check covers.
        if not relative.startswith((".godot/", "addons/", ".claude/worktrees/")):
            steps.append((f"compile {relative}", "--check-only", "--script", f"res://{relative}"))
    with ThreadPoolExecutor(max_workers=min(4, os.cpu_count() or 1)) as pool:
        results += pool.map(lambda step: run(step[0], godot, *step[1:]), steps)

    print("check: OK" if all(results) else "check: FAILED")
    return 0 if all(results) else 1


if __name__ == "__main__":
    sys.exit(main())
