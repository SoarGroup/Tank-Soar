# Decisions for generating TankSoar agents from English

The eight questions at the end of `TankSoar-IO-and-Actions.md`, answered by JL one at a time.

| # | Question | Decision (JL) |
|---|---|---|
| 1 | Goal form: a game has no end state, only a score | First bot, **mea-bot**: one ongoing task (`^flags.run-mode ongoing`) whose desireds are standing conditions to keep true (e.g. health above a threshold, energy above a threshold, the enemy in front); operators are chosen by means-ends analysis to restore whichever desired is unachieved. (8 Dec 2026) |
| 2 | World map: a tank senses only part of the world | mea-bot remembers, by x and y, the obstacles and the two chargers once seen (they never move); it acts on current senses for tanks, missiles and missile packs. Extended (JL, 8 Dec 2026): open cells seen are recorded too; the map is a full 14 x 14 grid of cells created at start, with fixed neighbour links (TS-010). |
| 3 | Look-ahead | No look-ahead: means-ends analysis and preferences only, no internal simulation (`^internal-actions false` throughout). |
| 4 | Output form: commands carry one named parameter each | Per-action output map: each action names its own command and parameter attribute (e.g. move -> `^move.direction <argument1>`), stated in English as one `Output for <action>:` line per action. Already covered by L10-018 (`^command-is-action-handle true` and per-action `^action` entries); no new convention (see `conventions.md`). |
| 5 | Several commands in one turn | The selected operator gives the move, turn, wait or fire; rules that fire with its application add the standing settings (shields on when a missile is incoming, radar on and its range as needed) in the same decision. Needs a new convention for parallel commands. |
| 6 | Turns with no action ready | A wait operator (`^move.direction none`) is proposed with a worst preference, so a turn with nothing better still produces output; max-nil-output-cycles stays at its default. |
| 7 | Command status and clean-up | Revised (JL, 8 Dec 2026): the library's L10-014 as it is. An operator is done when its command has `^status complete`; `^status error` rejects the operator (L10-019); agent-world removes an answered command as soon as its status arrives. (First answer, withdrawn: remove answered commands only with the next command.) To check in the first runs: TankSoar ends a turn at the first output-link change, so a removal made before the next command is written may end a turn with no action. |
| 8 | Inputs that change every turn | Current senses are used through i-supported elaborations (e.g. "enemy in front at distance 3"); only the map is o-supported: a fixed object seen by radar is recorded once at its computed x and y, never tied to radar identifiers. `^clock` and `^random` are tested only where needed. |

All eight decided 8 December 2026. Decisions 1 (standing desireds), 5 and 6 need changes to the library or the generator and new
World-Conventions; 2, 3, 4 and 8 are stated in mea-bot's English and its output map. Conventions:
`conventions.md`.
