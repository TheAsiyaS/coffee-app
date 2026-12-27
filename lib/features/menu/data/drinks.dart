import '../domain/drink.dart';

/// Recipes for one cup.
abstract final class Drinks {
  static const _singleShot = '1 espresso shot (about 9 g coffee, 30 ml)';
  static const _doubleShot = '2 espresso shots (about 18 g coffee, 60 ml)';

  static const espresso = Drink(
    name: 'Espresso',
    description:
        'A small, concentrated coffee, brewed with hot water under high '
        'pressure through finely ground beans.',
    shots: 1,
    ingredients: ['9 g finely ground coffee', '30 ml water'],
    steps: [
      'Press the ground coffee flat and firm in the basket.',
      'Brew for 25 to 30 seconds, until you have about 30 ml.',
    ],
  );
  static const ristretto = Drink(
    name: 'Ristretto',
    description:
        'A short espresso, made with the same coffee and about half the '
        'water. Thicker and less bitter.',
    shots: 1,
    ingredients: ['9 g finely ground coffee', '15 ml water'],
    steps: [
      'Press the ground coffee flat and firm in the basket.',
      'Brew as for an espresso, but stop at about 15 ml.',
    ],
  );
  static const americano = Drink(
    name: 'Americano',
    description:
        'Espresso with hot water, to reach the size of a normal cup of '
        'coffee.',
    shots: 2,
    ingredients: [_doubleShot, '150 ml hot water'],
    steps: [
      'Pour the hot water into the cup.',
      'Add the espresso on top, so its foam stays.',
    ],
  );
  static const icedAmericano = Drink(
    name: 'Iced Americano',
    description: 'Espresso over ice and cold water. Light and refreshing.',
    shots: 2,
    isCold: true,
    ingredients: [_doubleShot, '120 ml cold water', 'A glass of ice'],
    steps: [
      'Fill the glass with ice and add the cold water.',
      'Pour the espresso on top.',
    ],
  );
  static const latte = Drink(
    name: 'Latte',
    description:
        'Espresso with plenty of steamed milk and a thin layer of foam.',
    shots: 1,
    hasMilk: true,
    ingredients: [_singleShot, '200 ml milk'],
    steps: [
      'Heat the milk to about 60 °C and froth it lightly.',
      'Pour the milk into the espresso and finish with a little foam.',
    ],
  );
  static const latteMacchiato = Drink(
    name: 'Latte macchiato',
    description:
        'Steamed milk "stained" with espresso, which settles into layers.',
    shots: 1,
    hasMilk: true,
    ingredients: [_singleShot, '200 ml milk'],
    steps: [
      'Froth the hot milk, pour it into a tall glass and wait 30 seconds.',
      'Pour the espresso in slowly to get the layers.',
    ],
  );
  static const macchiato = Drink(
    name: 'Caffè macchiato',
    description: 'An espresso with a small spoon of milk foam.',
    shots: 1,
    hasMilk: true,
    ingredients: [_singleShot, '1 to 2 teaspoons milk foam'],
    steps: ['Brew the espresso.', 'Put the milk foam on top.'],
  );
  static const cappuccino = Drink(
    name: 'Cappuccino',
    description: 'A balance of espresso, steamed milk and thick foam.',
    shots: 1,
    hasMilk: true,
    ingredients: [_singleShot, '120 ml milk'],
    steps: [
      'Froth the milk until its volume grows by about half.',
      'Pour it into the espresso and finish with a thick layer of foam.',
    ],
  );
  static const flatWhite = Drink(
    name: 'Flat white',
    description:
        'Two shots of espresso with smooth, finely frothed milk. Stronger '
        'than a latte.',
    shots: 2,
    hasMilk: true,
    ingredients: [_doubleShot, '120 ml milk'],
    steps: [
      'Froth the milk very finely, without big bubbles.',
      'Pour it into the espresso close to the surface.',
    ],
  );
  static const cortado = Drink(
    name: 'Cortado',
    description: 'Equal parts of espresso and warm milk, with a double shot.',
    shots: 2,
    hasMilk: true,
    ingredients: [_doubleShot, '60 ml milk'],
    steps: [
      'Warm the milk without making much foam.',
      'Pour the same amount of milk as espresso into a small glass.',
    ],
  );
  static const mocha = Drink(
    name: 'Caffè mocha',
    description: 'Espresso and hot milk with chocolate.',
    shots: 1,
    hasMilk: true,
    sweetness: 2,
    ingredients: [
      _singleShot,
      '200 ml milk',
      '1 tablespoon cocoa',
      '1 to 2 teaspoons sugar',
    ],
    steps: [
      'Stir the cocoa and sugar into the hot espresso.',
      'Add the steamed milk.',
    ],
  );
  static const icedMocha = Drink(
    name: 'Iced caffè mocha',
    description: 'Espresso, chocolate sauce and cold milk over ice.',
    shots: 1,
    hasMilk: true,
    isCold: true,
    sweetness: 2,
    ingredients: [
      _singleShot,
      '2 tablespoons chocolate sauce',
      '180 ml cold milk',
      'Ice',
    ],
    steps: [
      'Stir the chocolate sauce into the hot espresso.',
      'Pour it over ice and add the cold milk.',
    ],
  );
  static const peppermintMocha = Drink(
    name: 'Peppermint mocha',
    description: 'A mocha with a touch of peppermint syrup.',
    shots: 1,
    hasMilk: true,
    sweetness: 3,
    ingredients: [
      _singleShot,
      '200 ml milk',
      '1 tablespoon chocolate sauce',
      '1 tablespoon peppermint syrup',
    ],
    steps: [
      'Stir the chocolate sauce and syrup into the hot espresso.',
      'Add the steamed milk.',
    ],
  );
  static const chocolateCoffee = Drink(
    name: 'Iced chocolate coffee',
    description:
        'Cold, blended coffee with chocolate. More dessert than drink.',
    shots: 1,
    hasMilk: true,
    isCold: true,
    sweetness: 3,
    ingredients: [
      '$_singleShot, cooled',
      '150 ml cold milk',
      '2 tablespoons chocolate sauce',
      'Ice',
    ],
    steps: [
      'Blend everything until smooth.',
      'Top with chocolate pieces if you like.',
    ],
  );
  static const affogato = Drink(
    name: 'Affogato',
    description: 'Vanilla ice cream with a hot espresso poured over it.',
    shots: 1,
    hasMilk: true,
    isCold: true,
    sweetness: 3,
    ingredients: [_singleShot, '1 to 2 scoops vanilla ice cream'],
    steps: [
      'Put the ice cream in a cold glass.',
      'Pour the hot espresso over it and eat it straight away.',
    ],
  );
  static const frappuccino = Drink(
    name: 'Frappuccino',
    description: 'Coffee, milk and ice blended into a thick, sweet drink.',
    shots: 1,
    hasMilk: true,
    isCold: true,
    sweetness: 3,
    ingredients: [
      '$_singleShot, cooled',
      '150 ml cold milk',
      '1 to 2 tablespoons sugar syrup',
      'A glass of ice',
    ],
    steps: ['Blend everything until smooth.', 'Top with cream if you like.'],
  );
  static const icedCaramelMacchiato = Drink(
    name: 'Iced caramel macchiato',
    description: 'Cold vanilla milk with espresso and caramel on top.',
    shots: 1,
    hasMilk: true,
    isCold: true,
    sweetness: 2,
    ingredients: [
      _singleShot,
      '180 ml cold milk',
      '1 tablespoon vanilla syrup',
      'Caramel sauce',
      'Ice',
    ],
    steps: [
      'Mix the milk and vanilla syrup over ice.',
      'Pour the espresso on top and finish with caramel.',
    ],
  );
  static const icedEspresso = Drink(
    name: 'Iced espresso',
    description: 'A double espresso over ice. Stronger than an iced coffee.',
    shots: 2,
    isCold: true,
    ingredients: [_doubleShot, 'A glass of ice'],
    steps: ['Fill a glass with ice.', 'Pour the espresso over it and stir.'],
  );
  static const icedCoffee = Drink(
    name: 'Iced coffee',
    description: 'Brewed coffee, cooled and served over ice.',
    brewedOunces: 8,
    isCold: true,
    ingredients: ['240 ml strong brewed coffee', 'A glass of ice'],
    steps: [
      'Brew the coffee a little stronger than usual and let it cool.',
      'Pour it over the ice. Add milk or sugar if you like.',
    ],
  );
  static const nitroColdBrew = Drink(
    name: 'Nitro cold brew',
    description:
        'Coffee brewed slowly in cold water, then filled with nitrogen for '
        'a creamy texture without milk.',
    brewedOunces: 8,
    isCold: true,
    ingredients: ['60 g coarsely ground coffee', '500 ml cold water'],
    steps: [
      'Leave the coffee in the water in the fridge for 12 to 18 hours.',
      'Filter it and serve 240 ml. This recipe makes 2 cups.',
      'For the foam you need a cream whipper with a nitrogen charger.',
    ],
  );
  static const cafeAuLait = Drink(
    name: 'Café au lait',
    description:
        'Brewed coffee and steamed milk in equal parts, without foam. Mild.',
    brewedOunces: 4,
    hasMilk: true,
    ingredients: ['120 ml brewed coffee', '120 ml milk'],
    steps: [
      'Heat the milk without frothing it.',
      'Pour the coffee and milk into the cup together.',
    ],
  );
  static const spicedCoffee = Drink(
    name: 'Spiced coffee',
    description: 'Brewed coffee with warm spices such as cinnamon.',
    brewedOunces: 8,
    sweetness: 1,
    ingredients: [
      '15 g ground coffee',
      '240 ml water',
      'A pinch each of cinnamon and cardamom',
      '1 teaspoon sugar',
    ],
    steps: [
      'Mix the spices with the ground coffee.',
      'Brew as usual and add the sugar.',
    ],
  );
}
