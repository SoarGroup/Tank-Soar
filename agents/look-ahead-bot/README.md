# look-ahead-bot

mea-bot3 with look-ahead in a fight. In the look-ahead it models its opponent with its own knowledge: it puts itself
in the enemy's place and lets its own rules choose the enemy's reply. Written by hand on 8 December 2026 from
`english-input.txt` (section "Look-ahead").

| File | Contents |
|---|---|
| `english-input.txt` | The English statement. |
| `look-ahead-bot.soar` | Loader: the shared library (v2.52 or later), `chunk never`, the matching hint, the rules, the map, the model. |
| `look-ahead-bot-rules.soar` | mea-bot3's rules (114 productions), renamed, reading `^senses` instead of `^io.input-link`. |
| `look-ahead-model.soar` | The look-ahead and the opponent model (48 productions). |
| `map-grid.soar` | The 14 x 14 map, written by `make_map.py`. |
| `trace-turns.soar` | Optional one-line-per-turn trace. |

## How it works

1. **Senses.** Every bot rule reads `(<s> ^senses ...)`. In the real state the senses are the input-link. This is what
   lets the same rules decide for another tank.
2. **A fight** is when the radar shows the enemy tank. The world then holds two tank objects (`^objects.tank`, L7-029):
   the tank, from its senses; and the enemy, at the cell the radar shows, with an assumed facing (toward the tank),
   5 missiles and its radar on.
3. **Combat candidates.** In a fight the bot's own proposals are rejected and every primitive action is proposed with
   no preferences: moves into open cells, turn left, turn right, fire, wait. They tie.
4. **Look-ahead (the library's selection-world).** Flags: `iterative-step tie-impasse`, `init-evaluation-depth one`.
   For each candidate, in an evaluation state with a copy of the world:
   - the candidate is applied to the tank's copy by internal application rules (L10-007): moves, turns, fire;
   - an `opponent-reply` operator gets an operator-no-change substate named like the bot, with `^opponent-model true`,
     `^self-tank` the enemy and `^other-tank` the tank, its own standing desireds and empty enemy memory, and
     `^senses` built from the world model (position, facing, missiles, blocked, smell, radar waves, radar). The bot's
     own rules propose the enemy's actions there; one is chosen at random among the best (all made indifferent, so the
     model never looks ahead itself) and applied to the enemy's copy;
   - the outcome gets a `^numeric-value` (`^better higher` on the desireds): 10 per hit on the enemy, -10 per hit
     taken, +3 if the enemy is in the tank's line of fire, -3 if the tank is in the enemy's, -2 per collision.
   The library turns the values into preferences and the best action is taken.
5. Rules that only the real state should run (settings, the map, the enemy memory, the bot's wait) test
   `^superstate nil`, so they do not run in the model. Look-ahead rules reach the real state through
   `^external-top-state` (in an evaluation state `^top-state` is the evaluation state itself). The map is shared with
   the look-ahead world (L7-040).

A look-ahead takes 7 decisions per candidate, about 60 for 8 candidates, within the environment's 100 decisions per
turn.

## Evaluation (8 Dec 2026)

Same set-up as mea-bot3's README: library v2.52 candidate, Soar 9.6.5, headless, default map, 300 turns or 50 points,
seeds 1 to 10, our tank red; hits from the environment's score log. mapping-bot stopped itself before the end in 2
games (left out); it and simple-sound-bot stop themselves in many others.

| Opponent | Bot | Games | Won / lost / drawn | Mean score | Fired | Hits landed : taken | Deaths | Collisions |
|---|---|---|---|---|---|---|---|---|
| obscure-bot | mea-bot3 | 10 | 7 / 3 / 0 | 20.7 : 15.1 | 24.2 | 17.0 : 14.8 | 1.5 | 0.3 |
| obscure-bot | look-ahead-bot | 10 | 3 / 7 / 0 | 9.6 : 13.9 | 18.1 | 9.3 : 10.4 | 1.7 | 6.0 |
| mapping-bot | mea-bot3 | 6 | 3 / 2 / 1 | 6.7 : 8.3 | 11.5 | 6.8 : 7.7 | 0.7 | 0.2 |
| mapping-bot | look-ahead-bot | 8 | 7 / 1 / 0 | 1.9 : 3.2 | 3.2 | 2.4 : 3.0 | 0.5 | 1.1 |
| wander | mea-bot3 | 10 | 8 / 0 / 2 | 15.8 : -8.8 | 11.8 | 5.2 : 0.0 | 0.0 | 0.6 |
| wander | look-ahead-bot | 10 | 9 / 0 / 1 | 15.9 : -8.6 | 10.8 | 5.5 : 0.0 | 0.0 | 0.0 |
| simple-sound-bot | mea-bot3 | 10 | 8 / 2 / 0 | 6.9 : 6.6 | 8.9 | 5.7 : 6.1 | 0.5 | 0.1 |
| simple-sound-bot | look-ahead-bot | 10 | 8 / 2 / 0 | 4.0 : 4.1 | 5.0 | 3.4 : 3.9 | 0.6 | 1.1 |
| **mea-bot3 (blue)** | **look-ahead-bot** | 10 | **7 / 3 / 0** | **12.0 : 5.9** | 20.9 | **8.6 : 6.4** | 1.2 | 1.6 |

Summary:
- **Against mea-bot3, the bot it models, look-ahead-bot wins 7 of 10.** Its model of the opponent is exact there,
  apart from the assumptions (facing, missiles, sound).
- **Against obscure-bot, whose behaviour it does not model, it loses 7 of 10** where mea-bot3 wins 7 of 10. It fires
  less, lands about half as many hits, and collides 6 times a game: in the model the enemy replies after the tank's
  move, so the model never predicts both tanks moving into the same cell in the same turn, and sideways moves score as
  safe.
- Against the tutorial bots the results are close to mea-bot3's.

Possible next steps: model the two moves as simultaneous (the enemy decides on the world before the tank's move) and
penalize ending next to the enemy; look two turns ahead; keep the enemy's last seen facing instead of assuming it;
compare the "itself" model with a worst-case model against obscure-bot.

## Generation time

Measured with the clock: 20:47:41 to 20:56:49 EST on 8 December 2026, about 9 minutes, to the end of the evaluation
(the design, the reading of the library's look-ahead, the rules, three debugging fixes and 50 games). The English, this
README and the record-keeping came after.

The three fixes found in testing: the library already gives the world its `^objects` (a second container doubled the
tanks); in an evaluation state `^top-state` is that state, so the model uses `^external-top-state`; and the opponent
model needs its own wait, or a model with nothing to do falls into a state no-change loop.

## Converted 9 December 2026

Converted to World-Conventions L7-045 to L7-048 (input interpretation, the view, `^self`) and L22-001 to L22-004 (the model of the other tank, simultaneous moves); the description of the model above is superseded by the header of `look-ahead-model.soar`: see `../CONVERSION-2026-12-09.md` and `../common/tank-world.soar`. The rule counts and results above are from before the conversion.
