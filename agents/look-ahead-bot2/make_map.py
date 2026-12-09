#!/usr/bin/env python3
"""Write map-grid.soar: the rule that builds look-ahead-bot2's 14 x 14 map (TankSoar convention TS-010).

One cell object per map square, (<c> ^x X ^y Y ^content unknown), with fixed neighbour links
^north ^east ^south ^west (north is y - 1, as in the environment); edge cells have no link off the
map. The links never change; a cell is not marked static (L7-028), because its ^content is set when it is first seen. Run: python3 make_map.py
"""
N = 14
DIRS = {"north": (0, -1), "east": (1, 0), "south": (0, 1), "west": (-1, 0)}


def var(x, y):
    return f"<c{x}-{y}>"


lines = [
    "## map-grid.soar -- look-ahead-bot2: 1 application. Written by make_map.py; do not edit by hand.",
    "## The map of the battlefield (TankSoar convention TS-010): 14 x 14 cells, all unknown at first, with",
    "## fixed neighbour links. Built when look-ahead-bot2 initializes, after initialize-look-ahead-bot2 has named the state. The map and its",
    "## cells are marked ^perceived true (grid convention G-08): only perception rules change them, never an operator.",
    "sp {look-ahead-bot2*apply*initialize-look-ahead-bot2*map",
    "   (state <s> ^operator.name initialize-look-ahead-bot2",
    "              ^world <w>)",
    "-->",
    "   (<w> ^map <m>)",
    "   (<m> ^perceived true ^width 14 ^height 14)",
]
cells = " ".join(var(x, y) for y in range(1, N + 1) for x in range(1, N + 1))
lines.append(f"   (<m> ^cell {cells})")
for y in range(1, N + 1):
    for x in range(1, N + 1):
        links = []
        for d, (dx, dy) in DIRS.items():
            nx, ny = x + dx, y + dy
            if 1 <= nx <= N and 1 <= ny <= N:
                links.append(f"^{d} {var(nx, ny)}")
        lines.append(f"   ({var(x, y)} ^x {x} ^y {y} ^type cell ^content unknown ^perceived true {' '.join(links)})")
lines.append("}")
open("map-grid.soar", "w").write("\n".join(lines) + "\n")
print("wrote map-grid.soar")
