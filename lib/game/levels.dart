import 'dart:math';

import 'sim.dart';

// A shaft that leads down to Quillby on the floor.
const _shaft = [Seg(30, 10, 30, 124), Seg(70, 10, 70, 124), Seg(30, 124, 70, 124)];

const levels = <Level>[
  Level(
    walls: _shaft,
    pins: [Seg(31, 60, 78, 60)],
    piles: [Pile(Kind.acorn, 38, 40, 8, 5)],
    hero: Point(50, 116),
    goal: 25,
    solution: [0],
    hint: 'Tap the pin to pull it out.',
  ),
  Level(
    walls: [..._shaft, Seg(50, 10, 50, 66)],
    pins: [Seg(49, 52, 22, 52), Seg(51, 52, 78, 52), Seg(31, 86, 78, 86)],
    piles: [Pile(Kind.water, 34, 29, 5, 7), Pile(Kind.acorn, 54, 32, 5, 6), Pile(Kind.ember, 36, 82, 9, 1)],
    hero: Point(50, 116),
    goal: 15,
    solution: [0, 1, 2],
    trap: [1],
    hint: 'Water cools embers into stone.',
  ),
  // Beetle on a slope: scare it, cool the embers, then open the gate.
  Level(
    walls: [
      Seg(8, 10, 8, 119), Seg(8, 119, 20, 125), Seg(20, 125, 88, 108), Seg(88, 10, 88, 108),
      Seg(8, 88, 46, 88), Seg(46, 10, 46, 88),
    ],
    pins: [Seg(47, 84, 92, 84), Seg(47, 58, 92, 58), Seg(47, 32, 92, 32), Seg(46, 116, 46, 82)],
    piles: [Pile(Kind.ember, 66, 78, 6, 1), Pile(Kind.water, 52, 46, 10, 3), Pile(Kind.acorn, 52, 14, 10, 4)],
    hero: Point(20, 115),
    beetles: [Point(76, 104)],
    goal: 12,
    solution: [0, 1, 2, 3],
    trap: [3],
    hint: 'Beetles run from embers.',
  ),
  // One pin holds acorns and embers together: grow moss in the ember chute first.
  Level(
    walls: [
      Seg(12, 10, 12, 78), Seg(28, 10, 28, 62), Seg(12, 78, 44, 96), Seg(44, 10, 44, 83), Seg(44, 92, 44, 114),
      Seg(88, 10, 88, 114), Seg(44, 114, 66, 124), Seg(66, 124, 88, 114),
    ],
    pins: [Seg(27, 52, 8, 52), Seg(29, 52, 92, 52)],
    piles: [
      Pile(Kind.water, 16, 32, 3, 6), Pile(Kind.ember, 32, 41, 3, 3),
      Pile(Kind.seed, 32, 80, 3, 2), Pile(Kind.acorn, 51, 32, 10, 5),
    ],
    hero: Point(66, 116),
    goal: 20,
    solution: [0, 1],
    trap: [1],
    hint: 'Watered seeds swell into moss.',
  ),
];
