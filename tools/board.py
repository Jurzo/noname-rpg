#!/usr/bin/env python3
"""Mirror one mission file to its item on the project board.

    python tools/board.py M-0001

The mission file is the source of truth; this never changes its status. If the
mission has no board item yet, this creates a GitHub issue, adds it to the
board and writes the link into the file's `Board:` line. Needs the `gh` command
signed in with the `project` scope.
"""

from __future__ import annotations

import json
import pathlib
import re
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

ROOT = pathlib.Path(__file__).resolve().parents[1]
REPO = "Jurzo/noname-rpg"
OWNER, PROJECT = "Jurzo", "2"
COLUMNS = {
    "draft": "Backlog",
    "accepted": "Ready",
    "in progress": "In progress",
    # Finished on its branch. GitHub moves it to Done when the merge closes the issue.
    "done": "In review",
    "dropped": "Done",
}


def gh(*args: str, stdin: str | None = None) -> str:
    result = subprocess.run(["gh", *args], input=stdin, capture_output=True, encoding="utf-8")
    if result.returncode != 0:
        sys.exit(f"gh {' '.join(args[:2])} failed: {result.stderr.strip()}")
    return result.stdout.strip()


def main() -> int:
    if len(sys.argv) != 2 or not re.fullmatch(r"M-\d{4}", sys.argv[1]):
        sys.exit("usage: python tools/board.py M-NNNN")
    found = list((ROOT / ".agentic" / "missions").glob(f"{sys.argv[1]}-*.md"))
    if len(found) != 1:
        sys.exit(f"{sys.argv[1]}: expected one mission file, found {len(found)}")
    path = found[0]
    text = path.read_text(encoding="utf-8")

    title = re.search(r"^# (M-\d{4}: .+)$", text, re.MULTILINE)
    status = re.search(r"^Status: (.+)$", text, re.MULTILINE)
    goal = re.search(r"^## Goal\n(.*?)(?=^## )", text, re.MULTILINE | re.DOTALL)
    board = re.search(r"^Board:(.*)$", text, re.MULTILINE)
    if not (title and status and goal and board) or status[1] not in COLUMNS:
        sys.exit(f"{path.name}: run python tools/check.py and fix the mission first")

    link = f"https://github.com/{REPO}/blob/main/{path.relative_to(ROOT).as_posix()}"
    body = f"{goal[1].strip()}\n\nMission file, once it is on main: {link}\n"
    issue = board[1].strip()
    if issue:
        gh("issue", "edit", issue, "--title", title[1], "--body-file", "-", stdin=body)
    else:
        issue = gh("issue", "create", "-R", REPO, "--title", title[1], "--body-file", "-", stdin=body)
        # Save the link at once, so that a later failure can't lead to a second issue.
        text = text[: board.start()] + f"Board: {issue}" + text[board.end() :]
        path.write_text(text, encoding="utf-8", newline="\n")

    closed = json.loads(gh("issue", "view", issue, "--json", "state"))["state"] == "CLOSED"
    if status[1] == "dropped" and not closed:
        gh("issue", "close", issue, "--reason", "not planned")
        closed = True
    column = "Done" if closed else COLUMNS[status[1]]

    # Adding an issue that is already on the board returns the existing item.
    calls = [("item-add", "--url", issue), ("view",), ("field-list",)]
    with ThreadPoolExecutor() as pool:
        added, project, fields = pool.map(
            lambda call: json.loads(
                gh("project", call[0], PROJECT, "--owner", OWNER, "--format", "json", *call[1:])
            ),
            calls,
        )
    field = next(f for f in fields["fields"] if f["name"] == "Status")
    option = next(o["id"] for o in field["options"] if o["name"] == column)
    gh(
        "project", "item-edit", "--id", added["id"], "--project-id", project["id"],
        "--field-id", field["id"], "--single-select-option-id", option,
    )
    print(f"{sys.argv[1]}: {column}, {issue}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
