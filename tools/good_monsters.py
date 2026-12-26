"""Writes the Harrier's list of good stock monsters (classes/harrier/good_monsters.lua).

    python tools/good_monsters.py <silvermere.db>

Reads the monsters aligned Good (0) or Lawful Good (4) from a silvermere SQLite database,
opened read-only. Only their kind numbers are written.
"""

import pathlib
import sqlite3
import sys

GOOD = (0, 4)
OUT = pathlib.Path(__file__).resolve().parent.parent / "classes/harrier/good_monsters.lua"

HEADER = """\
-- The kind numbers of the stock monsters aligned Good or Lawful Good, which cost evil points
-- to snipe (design/harrier.md, "Good monsters"): a script can't read a monster's alignment.
-- Made by tools/good_monsters.py; don't edit by hand.

local M = {}

M.GOOD = {}
for _, n in ipairs({
"""

FOOTER = """\
}) do
  M.GOOD[n] = true
end

--- Counts kind `number` as good too: for a pack with good monsters of its own.
function M.add(number) M.GOOD[number] = true end

--- Whether monster `m` is good.
function M.is_good(m) return M.GOOD[m.number] == true end

return M
"""


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    path = pathlib.Path(sys.argv[1]).resolve()
    db = sqlite3.connect(f"{path.as_uri()}?mode=ro", uri=True)
    rows = db.execute(
        "select number from monsters where alignment in (?, ?) order by number", GOOD
    )
    numbers = [n for (n,) in rows]
    lines = [
        "  " + ", ".join(map(str, numbers[i : i + 14])) + ",\n"
        for i in range(0, len(numbers), 14)
    ]
    OUT.write_text(HEADER + "".join(lines) + FOOTER, encoding="utf-8", newline="\n")
    print(f"{len(numbers)} good monsters in {OUT}")


if __name__ == "__main__":
    main()
