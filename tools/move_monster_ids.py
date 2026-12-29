"""Keeps the numbers of the zones' monsters, and of what they drop, when a server gets the monsters/ packs.

    python tools/move_monster_ids.py path/to/scripts/ids.lock

Until zones 0.3.0 (old_trade_road 0.42.0) these records were the zones' own. A record's number goes with its pack's name, and
characters carry items by number, so without this whatever they have from those monsters is lost. Run it once, with the
server stopped, before `silvermere scripts update`. It writes the old file beside the new one, as ids.lock.before-monsters.
"""

import pathlib
import re
import shutil
import sys

KINDS = {"monsters": "monster", "items": "item", "spells": "spell"}


def names(pack):
    """The pack's own records: {kind: {id}}."""
    out = {kind: set() for kind in KINDS.values()}
    for folder, kind in KINDS.items():
        out[kind] = {p.stem for p in (pack / folder).rglob("*.json")}
    return out


def renamed(text, packs):
    """The lock's text with the packs' records under their new names, and how many there were."""
    lines, n = text.split("\n"), 0
    have = {line.split(" = ")[0] for line in lines}
    for i, line in enumerate(lines):
        m = re.match(r"(\w+) (\w+):(\S+) = (\d+)", line)
        if not m or m[2] not in packs:
            continue
        kind, zone, name, number = m.groups()
        (moved, stay) = packs[zone]
        if kind in moved:
            ours = name in moved[kind]
        elif kind in ("message", "text"):
            # a monster's or a spell's own: its name, _ and what for. The longest name that fits has it
            def longest(of):
                fits = [i for k in ("monster", "spell") for i in of[k] if name.startswith(i + "_")]
                return max(map(len, fits), default=0)

            ours = longest(moved) > longest(stay)
        else:
            ours = False
        if ours:
            new = f"{kind} {zone}_monsters:{name}"
            if new in have:
                sys.exit(f"{new} has a number already: this has to run before the packs are updated. Nothing is changed.")
            lines[i] = f"{new} = {number}"
            n += 1
    return "\n".join(lines), n


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    root = pathlib.Path(__file__).resolve().parent.parent
    packs = {}
    for pack in (root / "monsters").glob("*_monsters"):
        zone = pack.name.removesuffix("_monsters")
        packs[zone] = (names(pack), names(root / "zones" / zone))
    lock = pathlib.Path(sys.argv[1])
    with open(lock, encoding="utf-8", newline="") as f:
        text, n = renamed(f.read(), packs)
    if n == 0:
        print("Nothing to rename.")
        return
    shutil.copyfile(lock, lock.with_name(lock.name + ".before-monsters"))
    with open(lock, "w", encoding="utf-8", newline="") as f:
        f.write(text)
    print(f"{n} names moved to the monsters' packs, each with its number.")


if __name__ == "__main__":
    main()
