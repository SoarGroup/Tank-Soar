# TankSoar: input-link, output-link and actions

Analysis of 8 December 2026 for generating TankSoar agents from English with the Soar-Lean-Agents
pipeline. Sources:
- the Soar Tutorial, Part III (`docs/Soar_Tutorial_Part_3_-_Subgoals.pdf`, sections 1.1-1.7);
- the environment code in `environment/` (SoarGroup/Domains-Eaters-TankSoar at c33ad98, 27 Jun 2024),
  mainly `soar/SoarTank.java` (input-link and commands), `world/TankSoarWorld.java` (one world update),
  `map/TankSoarMap.java` (radar, blocked, sound, incoming, missile flight), `players/TankState.java`,
  `config/TankSoarConfig.java` and `config/maps/tanksoar/objects/objects.txt` (object values);
- a probe agent run headless on Soar 9.6.5 (Linux), which printed the input-link and output-link
  for 4 decisions.

Where the code and the tutorial differ, the code is what the agent sees; each difference is marked
**Differs**.

## 1. Installation and running

TankSoar is not in the SoarSuite 9.6.4 or 9.6.5 downloads (the 9.6.5 suite's `Agents/` has the
blocks-world, water-jug and similar agents, and no environments). Its source is the Gridmap2D project
(Eaters, TankSoar, Taxi), now in `environment/`.

- Build: `SOAR_HOME=<SoarSuite folder> scripts/build.sh` compiles against the suite's
  `bin/java/sml.jar` (it must match the suite's native `Java_sml_ClientInterface` library).
- Run without the GUI: `scripts/run-headless.sh <config.cnf>`, for example
  `config/headless-example.cnf` (obscure-bot against mapping-bot, 300 updates, seed 1). Paths in a
  configuration are relative to `environment/`. Tested on Linux with Soar 9.6.5.
- Run with the GUI on Windows: `scripts\TankSoar.bat <SoarSuite folder> [config.cnf]` (needs Java 8 or later; uses the prebuilt `bin/TankSoar.jar`).
- One fix to the environment (commit 2): `Soar.seed()` sent `srand <seed>` to the kernel with no
  agent, which crashes Soar 9.6.5 (`CommandLineInterface::DoDecide`); each agent is now seeded when
  it is created.
- Bundled agents: `agents/tanksoar/obscure-bot.soar`, `tutorial/{wander, simple-bot,
  simple-sound-bot, mapping-bot}.soar`, and the VisualSoar template `template/tanksoar-default`
  (datamap of the input-link and output-link). In the headless test simple-bot stops itself at
  once: its monitor rules `interrupt` on a state no-change or a tie, and one occurs at the start
  (not yet examined). obscure-bot and mapping-bot play 300 updates.

## 2. Timing: decisions and world updates

- TankSoar runs each agent **until it produces output** (`RunAllTilOutput(sml_UNTIL_OUTPUT)`;
  `SoarConfig.runTilOutput` is true for TankSoar). One world update follows each round of output,
  so a decision that changes nothing on the output-link does not advance the world, and an agent
  must put a command on the output-link every update (`^move.direction none` is the wait).
  If no output comes, Soar stops after its `max-nil-output-cycles` decisions and the world
  updates with no command.
- Order of one world update (`TankSoarWorld.update`): read every tank's commands; fire (missile
  count -1); rotate; set shields; set radar switch and power; resolve moves (walls, head-on
  collisions, several tanks into one cell); charge on chargers; pay shield energy (20) and radar
  energy (the radar setting); collision damage; commit moves and pick up missile packs; fly
  missiles; launch new missiles; compute incoming; respawn killed tanks; then compute every
  tank's sensors (smell, sound, radar, blocked) and write the input-links.
- `^clock` is the world update count. **Differs:** it starts at 0 (the tutorial says 1).

## 3. Input-link

All values below were seen in the probe run unless marked "code only".

| Attribute | Values | Notes |
|---|---|---|
| `^blocked.{forward,backward,left,right}` | yes/no | Relative to the tank's facing. Blocked by an obstacle or a tank. Re-asserted after every attempted move or rotation, even when unchanged. |
| `^incoming.{forward,backward,left,right}` | yes/no | A missile flying toward the tank on that side, at any distance up to a wall or another tank. **Differs (bug):** on the first input (and after a respawn) forward and backward are swapped; later updates are correct. |
| `^rwaves.{forward,backward,left,right}` | yes/no | Another tank's radar reaches this tank from that side. **Differs (bug):** same forward/backward swap on the first input. |
| `^radar` | identifier, present only while the radar is on | One child per visible cell; the attribute is the cell's kind: `tank`, `obstacle`, `energy`, `health`, `missiles` or `open`. A cell gets one kind, in that order of priority. Each child has `^distance` and `^position left/center/right`; a `tank` child also has `^color`. Center cells run from distance 1 to the radar distance; left and right cells from 0 (beside the tank) to one less than the radar distance. Children are rebuilt (new identifiers) whenever the tank moves or turns. |
| `^radar-status` | on/off | |
| `^radar-setting` | 0-14 | The setting from `radar-power` (0 at start; values are clamped to 0-14). |
| `^radar-distance` | 0-14 | How far the radar reached (stops at the first obstacle or tank). 0 while off. |
| `^smell.color` | colour or `none` | The nearest other tank (Manhattan distance through walls; ties broken at random). |
| `^smell.distance` | integer, or the string `none` | **Differs:** the value changes type (integer/string) when no other tank exists. |
| `^sound` | silent/forward/backward/left/right | First step of the shortest path to the nearest tank within 7 that moved in the last update. |
| `^direction` | north/east/south/west | Facing. |
| `^x`, `^y` | 1-14 | Map position (the map is 16x16 with a border of rocks). |
| `^energy`, `^health` | 0-1000 | |
| `^missiles` | 0-N | |
| `^energyrecharger`, `^healthrecharger` | yes/no | On a charger. |
| `^shield-status` | on/off | |
| `^my-color` | red, blue, ... | |
| `^random` | 0.0-1.0 | Changes every update. |
| `^resurrect` | yes/no | **Differs:** named `resurrect` (the tutorial's text says `resurrected`); yes on the first input and after a respawn, no afterwards. |
| `^current-score.<color>` | integer per tank | **Differs:** not in the tutorial. One attribute per tank colour with its score. |

## 4. Output-link and actions

Each command is an identifier on the output-link with named parameters:

| Command | Parameter | Effect (code) |
|---|---|---|
| `^move` | `^direction forward/backward/left/right/none` | Move one cell relative to the facing; `none` is a wait. Into a wall or a tank: no move and -100 health. Two tanks moving head-on, or several into one cell: no move and -100 health each (times the number of others). Moving onto a missile pack: +7 missiles. |
| `^rotate` | `^direction left/right` | Turn 90 degrees. Any other value is accepted (status complete) and does nothing. |
| `^fire` | `^weapon missile` | Fire one missile ahead. The weapon value is ignored. With no missiles the command still gets status complete and nothing is fired. |
| `^radar` | `^switch on/off` | Turns the radar on or off. With no energy it switches itself off. |
| `^radar-power` | `^setting 0-14` | Radar range; each update the radar is on costs energy equal to the setting. If energy is below the setting, the setting drops to the energy left. |
| `^shields` | `^switch on/off` | Shields cost 20 energy per update; they drop when energy reaches 0. |

- **Status.** The environment adds `^status complete` or `^status error` to every command in the
  update that reads it, and skips any command that already has a status. It never removes commands:
  the agent must remove them (the tutorial agents do so on `^status`).
- **Several commands per update.** One of each kind may be issued in the same update (a second
  command of a kind gets `^status error`). Move and rotate exclude each other: when both are
  given, the rotation is done and the move gets `^status error`. **Differs (bug):** the move then
  has both `^status complete` and `^status error` (seen in the probe).
- Errors (`^status error`): an unknown command name, a missing parameter, an unknown move
  direction, a radar-power setting that is not an integer, a second command of the same kind.

## 5. Game rules (code values)

| Rule | Value | Differs from the tutorial |
|---|---|---|
| Start and respawn | health 1000, energy 1000, missiles 15; random cell, random facing | |
| Missile hit, shields down | health -400 | |
| Missile hit, shields up | energy -250, no health loss | |
| Hit or rammed while on a charger | killed at once | **Differs:** not in the tutorial |
| Energy charger | +250 energy per update (up to 1000) | |
| Health charger | +250 health per update (up to 1000) | **Differs:** the tutorial says 150 |
| Missile packs | at most 3 on the map, 5% chance per update of a new one, +7 missiles each | |
| Missile flight | 1 cell per update, every fourth update 2 cells; stops at an obstacle or the first tank | |
| Scoring | hit +2 to the shooter, -1 to the target; kill +3 to the killer(s), -2 to the killed tank | |
| End | first to `terminals.winning_score` (50 in `tanksoar.cnf`) or `terminals.max_updates` | |
| Stalemate reset | after 100 updates in which no tank fires (2 or more tanks), every tank is respawned | **Differs:** not in the tutorial |

## 6. What this means for generating TankSoar agents from English

These are the points where TankSoar differs from the worlds the pipeline generates now (puzzle
worlds with desireds, an internal model for look-ahead, one external command per decision). Each
needs a decision before generation starts.

1. **No goal, no end state.** A TankSoar agent plays until the game ends; success is a score. The
   library's ongoing mode (`^flags.run-mode ongoing`, L8-031) applies; desireds would describe
   standing aims (keep health above a threshold, keep the enemy in front) rather than a final state.
2. **Egocentric, partial input.** Sensors are relative to the facing (forward/left/...), radar only
   sees a 3-wide column ahead, and the rest is smell, sound, incoming and rwaves. A map of the world
   must be built by the agent (as mapping-bot does).
3. **No internal model of the other tanks.** Look-ahead (selection-world evaluation with an internal
   simulation of operators) can model the tank's own moves and resources but not where the enemy
   will be or what its missiles will hit. Agents are likely reactive or hierarchical
   (wander/chase/attack/retreat, as in the tutorial), with `^internal-actions false`.
4. **Output form.** Commands carry named parameters (`^direction`, `^switch`, `^setting`,
   `^weapon`), not argument1..n. The output map (World-Conventions L10-018) needs one entry per
   command naming its parameter.
5. **Several commands at once.** TankSoar takes fire, shields, radar and radar-power together with a
   move or a rotation in one update. agent-world sends one task operator's command per decision;
   either compound operators that output several commands, or parallel output rules, are needed.
6. **Output every update.** The world advances only on output, so the agent must always issue at
   least a wait; internal reasoning that spans decisions without output does not stop the world but
   delays the tank's next action until output appears.
7. **Command status.** `^status complete/error` arrives one update later; the library's command
   handling (output errors end in rejection, L19-007) fits, but the double status on a move with a
   rotation and the "complete" on a no-op fire or rotate must be expected.
8. **Inputs that change every update** (`^clock`, `^random`, radar children rebuilt on every move or
   turn) give new identifiers and o-support churn; rules should test values, not identifiers, and
   avoid o-supported copies of radar children.

Next step proposed: write the English statement of a first tank (the tutorial's simple-bot:
wander, chase on sound or smell, attack when the radar sees a tank, retreat when health or energy
is low, recharge on chargers) and record each of the decisions above as conventions.
