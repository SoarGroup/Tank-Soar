# Grid conventions: review and proposals (8 December 2026; all accepted by JL)

JL's point: the connections between grid cells never change, so look-ahead does not have to copy them,
and copying is expensive. Without look-ahead nothing is copied at all, so cells can also hold
information that changes when operators apply. The representation should therefore differ with and
without look-ahead. This note reviews what the World-Conventions and the existing grid tasks already
do, and proposes conventions (provisional IDs G-01 to G-12) for 2D grid worlds.

**Status.** All twelve were accepted by JL on 8 Dec 2026 (G-08 as revised: the map stays in the world,
marked `^perceived true`; G-12 with a warning above 1,000 cells). They are now rows of
World-Conventions-v6.xlsx, group "Grids":

| Proposal | World-Conventions | Proposal | World-Conventions |
|---|---|---|---|
| G-01 cells | L7-033 | G-07 no look-ahead | L7-039 |
| G-02 static topology | L7-034 | G-08 perceived map | L7-040 |
| G-03 direct links | L7-035 | G-09 unknown and revision | L7-041 |
| G-04 matching hints | L7-036 | G-10 egocentric to absolute | L7-042 |
| G-05 state not on cells | L7-037 | G-11 distance and steps | L7-043 |
| G-06 changing terrain | L7-038 | G-12 grid size | L7-044 |

## 1. What exists now

**Look-ahead copying** (selection-world, L14-026, L7-026):
- A look-ahead copies every world object and every attribute except those listed as
  `^dont-copy-object-attribute`.
- Relations are copied by `^copy-relation`; each copied relation finds its new arguments through the
  copy map.
- Three things are not copied:
  - **static objects** (`^static true`, L7-028): no rule but the initialize rule changes them; the
    copy holds the same identifier, and the copy map maps them to themselves;
  - **shared relations** (`^share-relation`, L7-028): a relation that no operator changes and whose
    arguments are all static;
  - **`^fixed` structures** (L7-017 to L7-024): constant attributes of an object that is copied;
    the copy shares the `^fixed` link.

**The look-ahead grid tasks already do most of this, though no convention says so for grids:**
- The families' **eight-puzzle and fifteen-puzzle** have:
  - cells as static objects (`^type cell ^id 11 ^static true`);
  - adjacency as a shared relation (`^share-relation adjacent`, relation objects with argument1/argument2
    and no direction);
  - tile positions as a copied relation (`^copy-relation at`).
- The **Rosie grid puzzles** (sudoku, tic-tac-toe, kenken, ...) have static locations
  (`^row ^column ^static true`). Changing state is in copied relations (`below`, `available`,
  `clear`) or in object attributes.
- Adjacency in these tasks is undirected: it says that two cells touch, not in which direction.

**mea-bot (written today) breaks the look-ahead form.** It does no look-ahead, so nothing is wrong
yet, but:
- its cells hold `^content`, which is written when the radar first sees a cell, so they cannot be
  static;
- its neighbour links are direct attributes on the cells (`^north <c>`). If a look-ahead copied such a
  cell, the copied `^north` would still point to the original neighbour, not to its copy.
- The map is on `^world`, so a look-ahead would copy all 196 cells.

## 2. Two facts that decide the form

1. **An identifier-valued attribute is safe in a copy only if its value is never copied.** A link
   from a cell to its neighbour (direct attribute or relation argument) stays correct in a copied
   world only when the neighbour is static, so that the copy holds the same identifier. Links can
   never go under `^fixed`, because `^fixed` holds constants (L7-017), and identifiers are not
   constants for this purpose.
2. **A copy is made only of what is in the world.** A structure the task keeps outside `^world`
   (on the top state) is never copied, whatever it holds. Look-ahead states can still read it through
   `^top-state`.

## 3. Proposals

**Every grid task**

- **G-01 Cells.**
  - One object per grid square, `(<objs> ^cell <c>)`, `(<c> ^type cell ^x <x> ^y <y>)` (or
    `^row ^column` where the task speaks of rows and columns).
  - The task states which way y runs (TankSoar: north is y - 1) and the grid's size
    (`^width ^height` on the grid or the world).
  - Squares outside the grid have no cell, and a cell on the edge has no link off the grid.
- **G-02 Topology is static.**
  - Cell coordinates and adjacency never change. A cell that carries only its coordinates, its
    adjacency and other constant properties (terrain that cannot change) is `^static true` (L7-028).
  - A generator never puts a changing attribute on a cell of a task with look-ahead (G-05).
- **G-03 Directed adjacency as direct links.**
  - Adjacency with a direction is written as direct attributes on the cell, `(<c> ^north <n> ^east <e>
    ^south <s> ^west <w>)`, and with 8 neighbours also `^north-east` and so on. It is allowed only
    when every cell is static (G-02), and is then shared by every look-ahead copy at no cost, with no
    relation to copy or join.
  - Undirected adjacency stays as now: an `adjacent` relation, declared `^share-relation` (L7-028).
  - A task uses one form or the other. Existing tasks keep theirs.
- **G-04 Matching hints.** A grid task gives matching hints sized to the grid: `production
  optimize-attribute cell <width x height>` (L3-095, L11-009).

**With look-ahead** (some task operator is evaluated by look-ahead, as defined in L7-022)

- **G-05 Changing state is never on a cell.**
  - What occupies a square, or a property that changes (a tile, a piece, the tank, a mark, a
    visited count), belongs to the occupant: either a copied relation between the occupant and the
    cell (`^copy-relation at`), or an attribute of the occupant whose value is a static cell
    (`(<tank> ^at <c>)`; safe by fact 1).
  - The cells, their links and the grid are shared by every copy, so one look-ahead step copies only
    the objects and relations that change.
- **G-06 Terrain that changes.** If some property of squares can change during the task (a wall
  that can be destroyed, food that is eaten), it is represented as an object or a relation per
  changing square (food at a cell), not as an attribute of the cell, so the cell stays static.

**Without look-ahead**

- **G-07 Cells may hold changing information (world state changed by operators).**
  - In a task with no look-ahead, nothing is copied. Cells may hold attributes that change
    (`^content`, `^visited`, `^last-seen`), written by operator applications or by rules that fire with
    an operator (TS-002), and the links may still be direct (G-03).
  - Cells are then not marked static. The task declares that it has no look-ahead (TS-013), and a
    generator checks that no operator can be evaluated by look-ahead before using this form.
  - If look-ahead is added later, the task moves to G-05/G-06 (or G-08).

**Knowledge built from perception**

- **G-08 A map built from perception is part of the world, marked perceived (JL, 8 Dec 2026).**
  - A map that an agent builds from what it senses (TankSoar's map of terrain seen by radar) stays in
    the world, `(<w> ^map <m>)`: conceptually it is the agent's knowledge of the world.
  - The map and its cells are marked `^perceived true`. Such an object is changed only by perception
    rules in the real state, never by an operator, and a look-ahead copy treats it as it treats a
    `^static true` object (L7-028): the copy holds the same identifier, and the copy map maps it to
    itself. Its direct links (G-03) therefore stay correct in every copy, and nothing of the map is
    copied.
  - A look-ahead sees the map as currently known. A perception rule that changes a cell while a
    look-ahead is under way changes it for that look-ahead too, which is what the look-ahead should
    use.
  - Needs a library change before any task with look-ahead uses it: selection-world's world copy must
    share `^perceived true` objects as it shares static ones. mea-bot does no look-ahead, so for now
    the mark only records the convention.
- **G-09 Unknown and revision.**
  - A remembered cell's content starts as `unknown`. It is set when first sensed, and revised only for
    a property the task says can change (G-06).
  - Things that move (tanks, missiles) are never stored in the map.

**Frames and distance**

- **G-10 Egocentric to absolute.**
  - In a world whose senses and actions are relative to the agent's facing, a direction table on the
    top state (`^directions.facing` with `^forward ^backward ^left ^right` for each absolute facing)
    turns relative directions into absolute ones and back.
  - The agent's place is an elaboration: its cell and its facing (TS-007).
  - Sensed positions (a radar's distance and column) become cells by walking the links from the
    agent's cell (TS-008), never by arithmetic on identifiers.
- **G-11 Distance and steps.**
  - Distance is Manhattan (4 neighbours) or Chebyshev (8 neighbours), compared on `^x ^y`.
  - "The step toward a target" is an elaboration per direction (the target's x or y is beyond the
    agent's), filtered by what blocks the step. Route planning (a path around obstacles) is a method
    the task states; it is not assumed.
- **G-12 Large grids.** The cost of a grid is (cells x links) WMEs once, plus matching. A task
  states its grid size, and a generator warns above 1,000 cells (TankSoar: 196 cells, about
  1,200 WMEs).

## 4. What this would change

| Task | Change |
|---|---|
| eight-puzzle, fifteen-puzzle, Rosie grid puzzles | None: they already follow G-02 and G-05 with undirected shared adjacency; G-01's coordinates and G-04's hints would be checked. |
| mea-bot | G-08: mark the map and its cells `^perceived true` (done 8 Dec 2026); the map stays in `^world`. |
| selection-world | G-08: the look-ahead world copy shares `^perceived true` objects like static ones (needed only when a task with a perceived map uses look-ahead). |
| TankSoar conventions | TS-007, TS-008 and TS-010 would cite G-10, G-08 and G-03. |
| Generators | Choose G-05 or G-07 from whether the task has look-ahead (the test of L7-022); write G-03 links or the shared `adjacent` relation; write G-04 hints. |
| World-Conventions | G-01 to G-12 as rows of a new group (e.g. "L7 World: grids"), citing L7-017 to L7-028 and L14-026. |
