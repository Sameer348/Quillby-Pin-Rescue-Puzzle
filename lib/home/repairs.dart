class Repair {
  const Repair(this.name, this.cost, this.story);
  final String name, story;
  final int cost;
}

/// Bought in this order; the tree is drawn from how many are done.
const repairs = [
  Repair('Patch the roof', 15, 'No more rain on my nose!'),
  Repair('Round front door', 15, 'It swings, it clicks, it is mine.'),
  Repair('Hearth and chimney', 20, 'A tame ember is a good friend.'),
  Repair('Patchwork bed', 20, 'Stitched from eleven lost mittens.'),
  Repair('Tinker bench', 25, 'Now, where did I leave my brass pins?'),
  Repair('Firefly lanterns', 25, 'They only ask for a bedtime story.'),
];
