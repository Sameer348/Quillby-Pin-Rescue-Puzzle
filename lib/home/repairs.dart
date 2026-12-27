class Repair {
  const Repair(this.name, this.cost, this.story);
  final String name, story;
  final int cost;
}

/// Bought in this order; the tree is drawn from how many are done.
const repairs = [
  Repair('Patch the roof', 15, 'No more rain on my nose!'),
  Repair('Round front door', 30, 'It swings, it clicks, it is mine.'),
  Repair('Hearth and chimney', 30, 'A tame ember is a good friend.'),
  Repair('Patchwork bed', 45, 'Stitched from eleven lost mittens.'),
  Repair('Tinker bench', 45, 'Now, where did I leave my brass pins?'),
  Repair('Firefly lanterns', 45, 'They only ask for a bedtime story.'),
  Repair('Woven rug', 45, 'My feet have never been so happy.'),
  Repair('Bookshelf', 60, 'Forty books about bolts. One about soup.'),
  Repair('Mushroom garden', 60, 'Red for looking at. Brown for supper.'),
  Repair('Rope swing', 60, 'Strictly for testing knots, of course.'),
  Repair('Weather vane', 75, 'Next time, I will see the storm coming.'),
  Repair('Welcome bunting', 90, 'Home at last. Thank you, friend.'),
];
