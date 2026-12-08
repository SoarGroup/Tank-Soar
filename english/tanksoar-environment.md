TankSoar: English description of the environment

Plain English summary of everything a TankSoar tank can sense and do, and of the rules of the
game, for writing tank agents in English. It is written from the TankSoar environment code
(environment/), the Soar Tutorial Part III and a probe run on Soar 9.6.5 (8 December 2026); where
the tutorial and the code differ, this follows the code. The attribute names that the agent sees
are given in the vocabulary at the end.

The world

The battlefield is a square grid of 14 by 14 cells, surrounded by a wall of rocks. Some cells hold
trees, which are obstacles: nothing can enter them and missiles stop at them. Every other cell is
open ground. Each cell has an x coordinate from 1 (left) to 14 (right) and a y coordinate from 1
(top) to 14 (bottom).

The map holds one energy charger and one health charger, which never move, and up to three packs
of missiles. A new pack of missiles appears in a random open cell from time to time (a 5 percent
chance each turn while there are fewer than three).

Each tank occupies one cell and faces north, east, south or west. Each tank has a colour, which
names it. Two or more tanks share the battlefield.

Time passes in turns. In each turn every tank chooses its actions, then the world changes all at
once: tanks turn and move, missiles fly, damage and charging are applied, and every tank senses the
new situation. A tank must send at least one action each turn; waiting is an action.

What a tank has

A tank has health, energy and missiles. It starts with 1000 health, 1000 energy and 15 missiles.
Health and energy never exceed 1000.

- Health is lost when the tank is hit by a missile with its shields down (400), when it runs into
  an obstacle or another tank (100), and all at once when it is hit or rammed while sitting on a
  charger. When health reaches 0 the tank is destroyed; it reappears at once in a random open cell,
  facing a random direction, with 1000 health, 1000 energy and 15 missiles.
- Energy is used by the shields (20 each turn they are on) and by the radar (each turn it is on,
  as much energy as its range). A missile that hits a tank with its shields up costs 250 energy and
  no health. With no energy, the shields and the radar switch off.
- Missiles are used one per shot. Driving onto a pack of missiles adds 7.

Sitting on the energy charger adds 250 energy each turn; sitting on the health charger adds 250
health each turn.

What a tank senses

All directions a tank senses are relative to the way it faces: forward, backward, left and right.

- Blocked: for each of the four directions, whether the next cell is blocked by an obstacle or a
  tank.
- Incoming: for each of the four directions, whether a missile is flying toward the tank from that
  side (it is seen at any distance, up to an obstacle or another tank).
- Radar waves: for each of the four directions, whether another tank's radar is reaching this tank
  from that side.
- Radar: when switched on, the radar sees a strip three cells wide straight ahead: the cells to the
  left and right of the tank, and the cells ahead in the left, centre and right columns, as far as
  its range or as far as the first obstacle or tank in the centre column, whichever is nearer. For
  each cell it sees, it reports what is there (a tank with its colour, an obstacle, the energy
  charger, the health charger, a pack of missiles, or open ground), how many cells ahead it is
  (0 for the cells beside the tank), and whether it is to the left, in the centre or to the right.
  The radar's range can be set from 1 to 14; the tank also senses how far the radar actually
  reached, whether it is on, and its range setting.
- Smell: the colour of the nearest other tank and its distance, counted in cells across and down
  (through obstacles). With no other tank, both are "none".
- Sound: the direction (forward, backward, left or right) of the first step on the shortest path
  to the nearest tank within 7 cells that moved in the last turn; otherwise silent.
- Its own state: its health, energy, number of missiles, colour, facing, x and y, whether it is on
  the energy charger, whether it is on the health charger, whether its shields are on, and whether
  it has just reappeared after being destroyed.
- The game: the turn number (starting at 0), the score of every tank by colour, and a random number
  between 0 and 1 that changes every turn.

What a tank can do

Each turn a tank may do any of these together, except that it cannot both move and turn in the
same turn (if it tries, it turns and does not move):

- Move one cell forward, backward, left or right, without changing the way it faces; or wait.
  A move into an obstacle or another tank fails and costs 100 health. If two tanks move into each
  other or into the same cell, none of them moves and each loses 100 health.
- Turn left or right by a quarter turn.
- Fire a missile straight ahead (if it has any).
- Switch the radar on or off, and set the radar's range from 1 to 14.
- Switch the shields on or off.

The environment answers each action with "complete" or "error" (for example, a second action of the
same kind in one turn is an error). The tank removes an action once it has been answered.

Missiles

A missile flies straight ahead from the cell in front of the tank that fired it, one cell each turn
and two cells every fourth turn. It stops at the first obstacle, and hits the first tank in its
path. Missiles pass over chargers and packs of missiles.

Scoring and the end of a game

A tank that hits another tank scores 2 and the tank hit loses 1. A tank that destroys another tank
scores 3 more, and the destroyed tank loses 2. The game ends when a tank reaches the winning score
(50 by default) or after a set number of turns. If no tank fires for 100 turns, every tank is
destroyed and reappears (this ends stalemates).

Vocabulary: the agent's input-link and output-link

  English                                   Input-link
  blocked forward/backward/left/right       ^blocked.forward ... yes/no
  missile incoming from a side              ^incoming.forward ... yes/no
  radar waves from a side                   ^rwaves.forward ... yes/no
  radar sees a <kind> at <distance>, <pos>  ^radar.<kind> with ^distance, ^position left/center/right
                                            (<kind>: tank (with ^color), obstacle, energy, health,
                                            missiles, open)
  radar on, range setting, distance seen    ^radar-status on/off, ^radar-setting, ^radar-distance
  nearest tank by smell                     ^smell.color, ^smell.distance (or none)
  sound                                     ^sound silent/forward/backward/left/right
  health, energy, missiles                  ^health, ^energy, ^missiles
  on the energy / health charger            ^energyrecharger yes/no, ^healthrecharger yes/no
  shields on                                ^shield-status on/off
  facing; position                          ^direction north/east/south/west; ^x, ^y
  colour                                    ^my-color
  just reappeared                           ^resurrect yes/no
  turn number; scores; random number        ^clock; ^current-score.<color>; ^random

  English                                   Output-link command
  move forward/backward/left/right; wait    ^move.direction forward/backward/left/right/none
  turn left/right                           ^rotate.direction left/right
  fire a missile                            ^fire.weapon missile
  switch the radar on/off                   ^radar.switch on/off
  set the radar's range to N                ^radar-power.setting N
  switch the shields on/off                 ^shields.switch on/off
  answer to an action                       ^status complete/error on the command
