# Decisions for generating TankSoar agents from English

The eight questions at the end of `TankSoar-IO-and-Actions.md`, answered by JL one at a time.

| # | Question | Decision (JL) |
|---|---|---|
| 1 | Goal form: a game has no end state, only a score | First bot, **mea-bot**: one ongoing task (`^flags.run-mode ongoing`) whose desireds are standing conditions to keep true (e.g. health above a threshold, energy above a threshold, the enemy in front); operators are chosen by means-ends analysis to restore whichever desired is unachieved. (8 Dec 2026) |
