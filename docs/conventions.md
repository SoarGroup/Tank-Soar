# TankSoar conventions (draft, 8 December 2026)

Conventions for TankSoar agents generated from English: first those that hold for every TankSoar
agent, then those for the first bot, mea-bot. They follow from the decisions in `decisions.md`, the
environment analysis in `TankSoar-IO-and-Actions.md` and the World-Conventions (Spec v8, library
v2.51). IDs here are provisional (TS-nnn general, MB-nnn mea-bot); once accepted, the general ones
would become rows of a TankSoar-specific sheet of World-Conventions-v6.xlsx (as the Thor-Soar rows
are L20). Values marked *(to set)* are for JL to choose.

## A. World-Conventions that apply as they are

| Convention | How it applies to TankSoar |
|---|---|
| L10-021 (environment interface stated in the description) | `english/tanksoar-environment.md` is the statement: every input-link attribute and output command with its values. |
| L10-018 (declared output map), L10-002 (generic external application) | Decision 4 needs **no new convention**: the map already allows `^command-is-action-handle true` (the action handle is the command, e.g. `^move`) and per-action `^action` entries with their own argument fields. TankSoar's map: move -> `^move.direction`, turn -> `^rotate.direction`, fire -> `^fire.weapon`, radar -> `^radar.switch`, radar-power -> `^radar-power.setting`, shields -> `^shields.switch`; done/success status `complete`, error status `error`. |
| L10-004 (non-object arguments passed unchanged) | Directions, on/off and range values are written as themselves. |
| L10-014 (command removed once answered) | Applies unchanged (decision 7, revised); see TS-004 for what to check. |
| L10-019, L10-020 (output errors) | `^status error` records a failed operator and rejects it (decision 7). |
| L10-009, L10-017 | No look-ahead in mea-bot: real states have `^internal-actions false`; no internal application rules are needed for it. |
| L8-031 (run mode) | `^flags.run-mode ongoing`. See TS-014 for the conflict with standing desireds. |
| L19-007 (stuck detection) | Applies, with TS-005: a stuck turn still issues a wait. |

## B. Conventions for every TankSoar agent (proposed)

**Turns and output**

- **TS-001 One output per turn.** TankSoar runs an agent until its first output-link change, then
  updates the world. Everything a tank does in a turn is written to the output-link in one decision,
  and every output-link change carries at least one new command.
- **TS-002 Parallel commands (decision 5).** The selected task operator writes the turn's main
  command: move, turn, wait or fire. Setting rules write shields, radar and radar-power in the same
  decision: they are application rules that test any selected task operator on the top state with
  `^internal-actions false` (so they are o-supported and fire in the decision that writes the main
  command), and write a setting only when the wanted setting differs from the sensed one
  (`^shield-status`, `^radar-status`, `^radar-setting`). At most one command of each kind per turn.
- **TS-003 Move and turn exclude each other.** No operator or setting rule writes both `^move` and
  `^rotate` in one turn (TankSoar turns and reports the move as an error).
- **TS-004 Command clean-up (decision 7, revised).** L10-014 applies unchanged: agent-world removes a
  command as soon as its `^status complete` arrives. To check in the first runs: if the removal
  reaches the output-link in a decision before the next command is written, TankSoar ends that turn
  with no action (TS-001), and the tank acts only every other turn.
- **TS-005 Wait is an action (decision 6).** A TankSoar wait is the command `^move.direction none`.
  The task proposes an external wait operator with a worst preference on the top state, so a turn
  with nothing better still produces output. It is a different operator from the library's internal
  wait in a state no-change (L4-006, L9-025), which writes nothing.
- **TS-006 Status anomalies.** A command with both `^status complete` and `^status error` (a move given
  with a turn) counts as an error. "complete" on a fire with no missiles or a turn with a bad value
  is not evidence of an effect; where it matters, rules check the effect on the input (missiles one
  fewer, new facing).

**Senses**

- **TS-007 Egocentric directions.** Senses are relative to the facing (forward, backward, left,
  right). Elaborations give each relative direction its absolute direction (north, east, south,
  west) from `^direction`, and the reverse; rules that relate senses to the map use absolute
  directions.
- **TS-008 Radar cells to map cells.** A radar cell at distance d and position p is at the absolute
  cell computed from the tank's x, y and facing: d cells ahead, and one cell to the left or right for
  positions left and right. (North is y - 1; the map is 1-14 in x and y.)
- **TS-009 Senses as elaborations (decision 8).** Current senses are used through i-supported
  elaborations (e.g. "enemy ahead at distance 3", "missile incoming from the left"). Rules test values,
  never radar identifiers (radar cells are rebuilt with new identifiers on every move or turn).
  `^clock` and `^random` are tested only where a rule needs them.
- **TS-010 The map (decisions 2 and 8; structure accepted by JL, 8 Dec 2026).** The map is a full
  14 x 14 grid created when the agent starts: `(<world> ^map <m>)`, `(<m> ^cell <c> ...)`, map and cells marked `^perceived true` (grid convention G-08), one cell
  per map square, `(<c> ^x 1-14 ^y 1-14 ^content <k>)` with `<k>` one of unknown, open, obstacle,
  energy-charger, health-charger. Each cell has fixed neighbour links `^north ^east ^south ^west`
  (made once, marked static, L7-028); edge cells have no link off the map. A cell's `^content` is
  set (o-supported) the first time the radar sees it, from unknown to what is there; obstacles and
  chargers never move and open ground stays open, so a content is never revised. Tanks, missiles and
  missile packs are never recorded. `(<m> ^energy-charger <c>)` and `(<m> ^health-charger <c>)` point
  to the chargers' cells once seen. Elaborations give the tank's place: `^cell` (the cell at its x and
  y) and `^ahead ^behind ^left ^right` (that cell's neighbours turned by its facing, TS-007), so rules
  name cells by links, not by arithmetic on x and y. Recording rules fire with any selected task
  operator on the top state, as TS-002. Size: about 1,200 working-memory elements, fixed.
- **TS-011 Respawn.** On `^resurrect yes` the tank's position, facing and resources have been reset;
  the map stays valid. Incoming and rwaves are not trusted on that turn, because the environment
  swaps forward and backward on its first input after a respawn (a defect to be fixed in
  `environment/`).
- **TS-012 smell distance** is an integer, or the string `none` when there is no other tank; rules
  test for `none` before comparing numbers.

**Tasks**

- **TS-013 No look-ahead by default.** TankSoar agents select by means-ends analysis and
  preferences; the other tanks and missiles are not modelled. An agent that uses look-ahead states it
  and what it models.
- **TS-014 Standing desireds do not end the task (decision 1).** Adopted in the library as World-Conventions
  **L8-038** (library v2.52 candidate, 8 Dec 2026): a desireds structure marked `^standing true` holds
  conditions to keep; achieving them all does not propose goal-completed, and a lost condition is
  unachieved again. Marked on the whole structure (JL), not per desired. Termination desireds, a
  repeat count of 0 and `^failure` still end the task.
- **TS-015 English statement.** A TankSoar agent's English names its desireds, its operators
  (actions and the conditions for proposing them), its setting rules (TS-002) and its thresholds,
  and refers to `english/tanksoar-environment.md` for the world; the `Output:` lines give the map of
  section A.

## C. Conventions for mea-bot (proposed)

- **MB-001 Task.** One ongoing task (`^flags.run-mode ongoing`) whose desireds are standing (`^standing true`, L8-038);
  no look-ahead (TS-013); operators chosen by means-ends analysis: an operator is proposed for an
  unachieved desired it can help achieve (`^flags.mea-operator-selection true`).
- **MB-002 Desireds** (thresholds accepted by JL, 8 Dec 2026), in priority order:
  1. not hit: no missile incoming (achieved by shields, by moving out of the line, or by leaving it);
  2. health at least 500;
  3. energy at least 300;
  4. missiles at least 3;
  5. an enemy found: an enemy tank is on the radar (JL, 8 Dec 2026: a desired to find an enemy);
  6. the enemy destroyed: the enemy found is in the centre column ahead and is fired at.
  When several are unachieved, the earlier one is pursued first (desired preferences).
- **MB-003 Operators** (each a task operator with an action handle, one command per turn):
  move toward a remembered charger (health or energy) by the step that shortens the distance and is
  not blocked or a remembered obstacle; turn toward a sound, smell or charger; fire when an enemy is
  in the centre column ahead and missiles remain; move sideways when a missile is incoming from ahead
  or behind; for the desired to find an enemy: turn toward the sound, or toward the smell, and move
  forward if open (else turn) when neither tells a direction; turn or move to bring a found enemy
  into the centre column; wait (TS-005).
- **MB-004 Settings** (TS-002): shields on while a missile is incoming or an enemy is on the radar
  within 5 cells, off otherwise and below 100 energy; radar on with range 8 while energy is at
  least 200, off below it.
- **MB-005 Chargers are dangerous with an enemy near.** Being hit or rammed on a charger is fatal:
  mea-bot leaves a charger when smell distance is at most 4 or an enemy is on the radar.
- **MB-006 No route planning.** Without look-ahead, the step toward a charger is chosen greedily on
  the map (shorter Manhattan distance, not blocked, not a remembered obstacle); it can stall behind
  trees, in which case wander takes over. A route method (e.g. follow a wall) would have to be
  stated in the English.
- **MB-007 Learning.** `chunk never`: with no look-ahead there are no results to learn from in the
  usual way, and changing inputs would make chunks over-specific *(to confirm)*.

## D. Changes needed outside the task before mea-bot can be generated

| Item | Where |
|---|---|
| TS-005 external wait as a task action | generator (WorldSpec/English) and the output map |
| TS-002 / TS-010 rules that fire with any selected task operator | generator form for "setting rules" and "map rules"; World-Conventions |
| TS-014 standing desireds | done: L8-038, agent-world*propose*goal-completed (library v2.52 candidate) |
| TS-011 forward/backward swap on the first input | `environment/src/.../SoarTank.java` |
