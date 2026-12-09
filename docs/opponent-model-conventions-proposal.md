# Proposed conventions: modelling other agents, and look-ahead in ongoing tasks

Status: **reviewed and entered** 9 Dec 2026 (proposed 8 Dec 2026): O-01 to O-09 accepted (revised), O-10 withdrawn, L3-020 revised. World-Conventions IDs: O-01 L7-045; O-02 L7-046 and L22-001; O-03 L22-002; O-04 L7-047 (reconciled with L6-015) and L22-002; O-05 L22-003; O-06 L7-048; O-07 L22-004; O-08 L14-076; O-09 L15-029; new level L22 Multi-agent (sheet Multi-agent), for JL to accept, change or reject one at a time. Drawn from building
`agents/look-ahead-bot` (mea-bot3 with one-turn look-ahead in a fight, the opponent modelled by the bot's own rules).
World-Conventions IDs will be given when accepted, as for the grid set (G-01 to G-12 became L7-033 to L7-044).

## A. Representing another agent's point of view

**O-01. Only input interpretation reads the input.** ACCEPTED (JL, 9 Dec 2026), revised from the first proposal.
Only input-interpretation rules read the input. They put what is sensed, the agent itself included, into the scene and
world. Egocentric relations (blocked forward, an enemy on the left, a missile from behind) are elaborations computed
from the world and the agent's point of view, never read from the input. A relation the world cannot support (for
example sound, in a model) is absent; rules do not treat absent as "no".
Extends L20-049, L3-092 and L1-021 (Thor-Soar, 30 Nov 2026) to every agent. No `^senses` layer (first proposal, rejected
in favour of this). Impact: Thor-Soar already follows it; library, puzzle and Rosie agents unaffected; the TankSoar bots
(mea-bot to look-ahead-bot) are to be converted; the generator writes input-interpretation rules apart from decision
rules.

**O-02. The point of view: `^self` and `^other`.** ACCEPTED (JL, 9 Dec 2026), revised from the first proposal and
corrected the same day to build on the library's `^world.self` (L7-002, L7-015).
The agent is an object in the scene and world: the library's `^world.self` (L7-002), copied into look-ahead and re-linked
(L7-015). Each state names its point of view with `^self <object>`, and `^other <object>` for each other agent it
models. By default (a library elaboration, in real and look-ahead states) `^self` is `^world.self`. Only in a model of
another agent (O-03) does `^self` point at that agent's object, with `^other` at `^world.self`; the world copy is shared,
so the model cannot change `^world.self` itself. Egocentric elaborations (O-01) and internal application rules (L10-007)
act on `^self`, so one set of rules serves every point of view.
Impact: Thor-Soar's `^self` comes from `^world.self` (only `^mobile` of it is copied, L20-005); to check on the PC how
`^world.self` relates to `^scene.self.pose`, and whether Thor's look-ahead moves the pose. TankSoar bots: the tank's own
object becomes `^world.self`; `^self-tank`/`^other-tank` become `^self`/`^other`. Agents without a body: not applicable.

**O-03. A model of another agent is a substate.** ACCEPTED (JL, 9 Dec 2026), revised from the first proposal.
Another agent's action is predicted by an operator, `other-agent-action`, whose operator-no-change substate models that
agent: named like the agent (so the agent's own decision rules run in it), marked `^agent-model true`, with `^self` the
other agent's object and `^other` the agent's own object (both in the shared world copy), and its own desireds and
memory. It never shares the real state's desireds object (achieved/unachieved marks would mix the two agents' goals).
The model knows only what the agent believes: the world copy and the stated assumptions (O-06). With O-01 and O-02 the
egocentric relations come out from the other agent's point of view with no extra rules. The names are general, so the
same form serves cooperating agents; "opponent" is only TankSoar's wording (look-ahead-bot: `opponent-reply`,
`^opponent-model`, to be renamed).

**O-04. Rules for the real situation test `^real true`.** ACCEPTED (JL, 9 Dec 2026), revised from the first proposal.
Rules that may act only on the real situation (settings, recording the map, memory, the external wait) test `^real true`
(L7-004), never `^superstate nil`. The library gives a model of another agent (a substate of `other-agent-action`,
O-03) `^real false` wherever it is created, as it does for evaluate-operator states, so `^real true` stays the one test.
Library change (soar-base): do not copy `^real` into an `other-agent-action` substate; mark it `^real false`.

**O-05. A model can always act, and never looks ahead itself.** ACCEPTED (JL, 9 Dec 2026), revised from the first
proposal.
(1) Library: in a model of another agent (`^agent-model true`) every proposal is made indifferent, so the model chooses at
random among the actions the agent's own preferences leave best, and never ties or looks ahead. (2) Task: the task
declares the other agent's default action, which the model proposes with a worst preference; the English states it
(TankSoar: "When nothing else applies, the other tank waits.").
Why: without a default action a model with nothing to do fell into a loop of nested substates (depth 50, run halted);
without indifference a tie in the model would start a look-ahead within the look-ahead.
Possible later extension (not part of the convention): models that look ahead themselves, with a depth limit.

**O-06. Assumptions are stated and marked.** ACCEPTED (JL, 9 Dec 2026), revised from the first proposal.
(1) Every value the agent assumes about an object it cannot fully sense is written in the English as an assumption, with
the reason. (2) An assumed attribute is marked on the object by name, e.g. `(<tank> ^facing west ^assumed facing
^assumed missiles)`; rules that care can tell assumed from sensed, others read the value as usual. (3) When the attribute
is sensed, the sensed value replaces the assumed one and the mark is removed; a value seen earlier but not now is
remembered, not assumed, and is not marked. (4) The mark is copied into look-ahead with the object.
Thor-Soar: the placeholder properties of `thor-soar*apply*assume-successful-grounding*placeholder-properties` (L13) use
the same mark (one rule to change).

## B. Look-ahead in an ongoing, real-time task

**O-07. The world model says who moves when.** ACCEPTED (JL, 9 Dec 2026), revised from the first proposal.
(1) A task's world model declares whether agents act simultaneously (TankSoar) or in turn (board games, dialogue).
(2) Simultaneous: the other agent's action is predicted from the world as it was before the agent's own action, and both
are applied together; clashes are resolved by the task's action model following the environment's rules (both entering
one cell is a collision; both missiles fly). One turn ahead the prediction does not depend on the candidate, so it can
be made once per turn (look-ahead-bot: 1 model run instead of 8). (3) In turn: the other agent's action is predicted
from the world after the agent's action.
Why: look-ahead-bot predicted the enemy's reply after its own move, so it never predicted both tanks entering one cell:
6 collisions a game against obscure-bot (mea-bot3: 0.3). look-ahead-bot is to be changed to simultaneous.

**O-08. Standing desireds are evaluated with numbers.** ACCEPTED (JL, 9 Dec 2026), revised from the first proposal.
(1) A task with standing desireds (L8-038) that uses look-ahead defines the value of an outcome; the English states it as
a scoring rule. (2) The value is put on the evaluation state as `^numeric-value` once the step's outcome is known (after
the other agent's action, O-07); the task's desireds declare `^better higher` or `^better lower`. (3) The value is
computed from the world copy, not the input (O-01). No library default value (achieved standing desireds would miss
what matters most in TankSoar, hits).
Why: standing desireds never succeed or fail, so look-ahead has nothing else to compare. look-ahead-bot: 10 per hit
made, -10 per hit taken, +/-3 for lines of fire, -2 per collision.

**O-09. Look-ahead fits the decision budget of a turn.** ACCEPTED (JL, 9 Dec 2026), revised from the first proposal.
(1) The English of a task that looks ahead in an ongoing environment states the decision budget per environment step
(TankSoar: Soar's `max-nil-output-cycles`, 100) and whether it can be raised (yes in a simulation that waits for its
agents; no in real time). (2) The look-ahead is designed to fit: candidates x decisions per evaluation, plus the other
agent's prediction (once per turn under O-07). (3) Test runs check that no look-ahead was cut off (the library writes
"no longer the tied item" when a tied candidate is removed before its evaluation finishes).
Why: look-ahead-bot uses about 60 decisions (8 x 7); in its first version evaluations hung, the input changed, and the
tank did nothing for whole turns.

**O-10. Look-ahead reaches the real state through `^external-top-state`.** WITHDRAWN (JL, 9 Dec 2026): already
L6-014 (Accepted). look-ahead-bot's first version broke L6-014; the lesson is to check generated rules against the spec.

## Placement (JL, 9 Dec 2026)

| Goes to | Conventions |
|---|---|
| Main World-Conventions (with the rows they extend) | O-01 and the L3-020 revision; O-02 first part (`^self` on every state, default `^world.self`); O-04; O-06; O-08; O-09 |
| New "Multi-agent" sheet in World-Conventions-v6.xlsx, with its own section in the spec (like the Thor-specific sheet; one ID scheme) | O-02 second part (`^self`/`^other` in a model); O-03; O-05; O-07 |

The multi-agent rows refer back to the main rows they depend on (O-01, O-02, O-04, O-06, O-08).

## Cross-check against the spec (World-Conventions-Spec-v8, 9 Dec 2026)

| Proposal | Existing rows | Relation |
|---|---|---|
| O-01 | L20-049, L3-092, L1-021, L0-112, L7-042 | Extends them to every agent. **L3-020** ("copy input values, or the whole ^io, onto a substate") conflicted in part. **Revised (JL, 9 Dec 2026):** a substate that needs something sensed reads it from the world or scene, or from an elaboration derived from them (O-01), never from copied input; rationale kept (one place to change if the source changes). |
| O-02 | L7-002, L7-015, L20-005 | Builds on the library's `^world.self`. |
| O-04 | L7-004 | Uses it; adds `^real false` for models of other agents. |
| O-08 | L14-008, L14-032 | Uses them (`^better` on the desireds, `^numeric-value` on the evaluation state); adds that tasks with standing desireds must define a value. |
| O-09 | L6-009 | The budget is agent-world's `max-nil-output-cycles 100`; raising it is a task override. |
| O-10 | L6-014 | Duplicate; withdrawn. |

## C. Possible library support

- A standard hook in selection-world for an "other agent's reply" step (O-03, O-05, O-07).
- Sharing `^perceived true` objects in the look-ahead world (already called for by L7-040; To-do row 63). look-ahead-bot
  has its own rule that puts the perceived map into the look-ahead world.
