# Conversion of the TankSoar bots to the new conventions (9 December 2026)

All four bots (mea-bot, mea-bot2, mea-bot3, look-ahead-bot) were converted to World-Conventions L7-045 to L7-048 and,
for look-ahead-bot, L22-001 to L22-004 (accepted by JL on 9 Dec 2026; SoarGroup/tank-soar
docs/opponent-model-conventions-proposal.md). Their English statements are unchanged, except look-ahead-bot's
"Look-ahead" section (simultaneous moves, the assumptions).

## What changed

**Shared file `agents/common/tank-world.soar`** (47 productions), loaded by every bot:
- **Input interpretation** (the only rules that read `^io.input-link`, L7-045): the tank is the world's `^self` (L7-002)
  with its position, resources and settings, and its percepts of the turn in absolute directions (incoming missiles,
  radar waves, sound, smell, blocked sides); the turn is the world's `^clock`; the radar's sightings are placed on cells
  (`^radar-sighting`, for map recording), and the tanks and missile packs it shows become world objects.
- **The egocentric view** `(<s> ^view <v>)`, elaborated from the world and the state's `^self` only. It keeps the
  input-link's attribute names, so the bots' decision rules read `^view` where they read `^io.input-link` before.
  A relation the world cannot support is absent: another tank's sound and incoming missiles are unknown, so a model of
  it has none; its blocked sides, smell, radar and radar waves are computed from the world.
- **The point of view** `^self` defaults to the world's `^self` (L7-046); a model of another agent sets its own.
- **Interim**, until the library does it (Soar – To-do row 73): in look-ahead, the copy of the world's `^self` gets all
  of the original's attributes (the library copies only `^mobile`).

**Each bot's rules:** `^io.input-link` replaced by `^view`; map recording reads `^radar-sighting`; map and memory rules
test `^real true` instead of `^superstate nil` (L7-047). Settings rules still test `^superstate nil` (they write the
output-link of the top state, L6-015).

**look-ahead-bot's model** (`look-ahead-model.soar`, rewritten):
- the enemy object comes from input interpretation; its unsensed values are assumed and marked `^assumed` (L7-048);
- simultaneous moves (L22-004): the candidate is recorded as a pending action; `other-agent-action` (required) gives a
  substate with `^agent-model true`, `^self` the enemy and `^other` the tank (L22-001, L22-002), whose view comes from
  the shared rules on the world before either action; the bot's own rules choose the enemy's action; `resolve-moves`
  applies both moves and turns together (same cell or swap: both stay, a collision each); `resolve-fire` applies both
  missiles; then the numeric value (L14-076);
- the 15 rules that built the opponent's senses are gone; model indifference and default wait as in L22-003 (interim
  bot rules until the library has them).
- About 9 decisions per candidate, 80 per look-ahead, within the 100 per turn (L15-029); no look-ahead was cut off in
  the 50 test games.

## Check: the view equals the input

For the converted mea-bot, a check rule compared the view with the input-link for every operator chosen for its own
turn (blocked, incoming, radar waves, sound, radar items): no difference in 300 turns. The converted bots decide from the
same information as before. Their games still differ from the earlier ones, because random choices among indifferent
operators depend on the order in which the operators were proposed, which the new rules change.

## Results (10 seeds, 300 turns; same set-up as before)

| Bot | Opponent | Before (8 Dec) won-lost-drawn | After won-lost-drawn | Hits landed : taken, before -> after | Collisions, before -> after |
|---|---|---|---|---|---|
| mea-bot | obscure-bot | 0-9-1 | 0-10-0 | 4.7 : 10.2 -> 5.7 : 13.4 | 6.7 -> 7.3 |
| mea-bot2 | obscure-bot | 2-8-0 | 3-7-0 | 6.6 : 10.5 -> 9.0 : 11.8 | 1.2 -> 1.3 |
| mea-bot3 | obscure-bot | 7-3-0 | 5-4-1 | 17.0 : 14.8 -> 14.3 : 13.4 | 0.3 -> 0.6 |
| look-ahead-bot | obscure-bot | 3-7-0 | 5-5-0 | 9.3 : 10.4 -> 11.1 : 10.6 | 6.0 -> 4.3 |
| mea-bot2 vs mea-bot | | 5-3-2 | 5-3-2 | | |
| mea-bot3 vs mea-bot | | 8-2-0 | 6-4-0 | | |
| mea-bot3 vs mea-bot2 | | 5-5-0 | 7-3-0 | | |
| look-ahead-bot vs mea-bot3 | | 7-3-0 | 4-6-0 | 8.6 : 6.4 -> 7.7 : 6.6 | 1.6 -> 2.6 |

Against the tutorial bots the results are close to before: wander 10 wins each for mea-bot to mea-bot3, 8 wins and 2
draws for look-ahead-bot; simple-sound-bot 6, 9, 10 and 9 wins; mapping-bot (games with a result) 2-5, 5-1, 4-1-1 and
4-1-1.

Reading the results:
- For mea-bot to mea-bot3 the decisions use the same information, so the differences measure the noise of a 10-game
  series: a bot can move by two or three wins out of ten with no change in its knowledge. Earlier comparisons between
  bots that differ by that much should be read with this in mind; 30 or more games per pairing would be needed.
- look-ahead-bot with simultaneous moves: against obscure-bot 5-5 (before 3-7) with fewer collisions (4.3, before 6.0),
  but it still collides more than mea-bot3, and against mea-bot3 it now loses 4-6 (before 7-3). Collisions are also
  higher against wander (3.9 a game): the model predicts that every tank thinks like mea-bot3, which a random wanderer
  does not.

## Generation time

10:44:28 to 10:57:31 EST, 9 December 2026, about 13 minutes: the shared file, the four conversions, the view check and
the 200 test games. This note and the record-keeping came after.
