class WordCategories {
  static const Map<String, List<String>> categories = {
    'Animals': [
      'Cat',
      'Dog',
      'Lion',
      'Elephant',
      'Tiger',
      'Monkey',
      'Giraffe',
      'Zebra',
      'Bear',
      'Wolf',
      'Fox',
      'Panda',
      'Kangaroo',
      'Rabbit',
      'Deer',
      'Crocodile',
      'Hippo',
      'Rhinoceros',
      'Leopard',
      'Cheetah',
      'Squirrel',
      'Otter',
      'Beaver',
      'Hedgehog',
      'Badger',
      'Moose',
      'Buffalo',
      'Camel',
    ],
    'Objects': [
      'Phone',
      'Chair',
      'Table',
      'Bottle',
      'Laptop',
      'Car',
      'Watch',
      'Backpack',
      'Camera',
      'Headphones',
      'Spoon',
      'Fork',
      'Knife',
      'Lamp',
      'Clock',
      'Wallet',
      'Glasses',
      'Umbrella',
      'Shoes',
      'Hat',
      'Book',
      'Pen',
      'Notebook',
      'Couch',
      'Television',
      'Refrigerator',
    ],
  };

  static List<String> getWords(String category) {
    if (category == 'Random') {
      return categories.values.expand((e) => e).toList();
    }
    return categories[category] ?? [];
  }
}
