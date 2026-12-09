# look-ahead-bot2

look-ahead-bot (as converted on 9 December 2026: World-Conventions L7-045 to L7-048, L22-001 to L22-004) with two
turns of look-ahead and a penalty for ending next to the enemy. Written by hand on 9 December 2026 from
`english-input.txt` (changes marked [v2]).

| File | Contents |
|---|---|
| `look-ahead-bot2.soar` | Loader: the library (v2.52 or later), `chunk never`, `max-nil-output-cycles 2000`, `../common/tank-world.soar`, the rules, the map, the model. |
| `look-ahead-bot2-rules.soar` | mea-bot3's rules (114 productions), reading `^view`. |
| `look-ahead-model.soar` | The look-ahead and the model of the other tank (56 productions). |

## What changed from look-ahead-bot

- **Two turns.** After the first turn is resolved in an evaluation state, `next-turn` clears the pending actions and
  every action is proposed again; they tie, and the library evaluates each in its own copy (the enemy's second action
  again from the model). Only an outcome after the second turn gets a value; the library gives each first-turn action the
  value of its best second-turn action. Flags: `iterative-step tie-impasse`, `init-evaluation-depth one`,
  `max-evaluation-depth 2` (the library first looks one turn ahead, finds every action at the depth limit, then looks
  two turns ahead).
- **Score** as before plus -2 for ending next to the enemy. Given as a cost (`^better lower`, the score negated): the
  library's bound passing between levels (L16-020) assumes lower is better.
- **Budget** (L15-029): about 900 decisions per look-ahead (8 first actions x about 110), so the loader raises
  `max-nil-output-cycles` to 2,000. Headless TankSoar waits for its agents; in real time this would not fit.
- **The model is reproducible.** The random generator is reseeded (`srand 7`) when a model starts, so a situation
  evaluated twice (iterative deepening re-evaluates every action) gets the same prediction. With different predictions,
  the preferences from two evaluations of the same action contradicted each other and Soar stopped at a conflict
  impasse. The tank's own later random choices follow from this seed.
- **Look-ahead copies leave out the real turn's percepts**, and the copy of the tank is o-supported (both in
  `../common/tank-world.soar`, so look-ahead-bot has them too). With an i-supported copy, an imagined move left the old
  position beside the new one; look-ahead-bot's results did not change when this was fixed (rerun: identical).
- The bot's own task operators are rejected in look-ahead states; only combat candidates are evaluated.

## Evaluation (9 Dec 2026; 10 seeds, 300 turns, our tank red)

| Opponent | look-ahead-bot (won-lost-drawn) | look-ahead-bot2 | Hits landed : taken, v1 -> v2 | Collisions, v1 -> v2 |
|---|---|---|---|---|
| obscure-bot | 5-5-0 | 5-5-0 | 11.1 : 10.6 -> 13.4 : 11.9 | 4.3 -> 3.7 |
| mapping-bot (games with a result) | 4-1-1 (6) | 7-3-0 (10) | 2.3 : 3.0 -> 5.9 : 7.3 | 0.3 -> 1.3 |
| wander | 8-0-2 | 10-0-0 | 5.1 : 0 -> 6.3 : 0 | 3.9 -> 2.9 |
| simple-sound-bot | 9-0-1 | 8-2-0 | 2.6 : 2.8 -> 5.1 : 5.1 | 0.8 -> 2.4 |
| mea-bot3 (blue) | 4-6-0 | 5-4-1 | 7.7 : 6.6 -> 10.8 : 10.4 | 2.6 -> 0.0 |
| look-ahead-bot2 vs look-ahead-bot | | 4-5-1 | 6.4 : 6.7 | 1.3 |

- No clear gain: every difference is within the 1-3 wins that a 10-game series moves by with no change in knowledge
  (`../CONVERSION-2026-12-09.md`). Two turns raise the fighting (more hits both ways) and reduce collisions against
  obscure-bot, wander and mea-bot3, but not against the tutorial bots that the model does not describe.
- **Open fault:** 3 of 60 games still stopped at a conflict impasse (obscure-bot seed 8, mapping-bot seed 4,
  simple-sound-bot seed 4); those games ended early with our tank's score at that point.

## Generation time

11:16:32 to 11:32:07 EST, 9 December 2026, about 16 minutes, to the end of the 60 evaluation games and the rerun of look-ahead-bot
(9 minutes of running games). This README and the record-keeping came after.
