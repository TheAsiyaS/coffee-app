# Coffee House

A coffee app for Android, iOS and the web, built with Flutter. Say what you feel
like, get three coffees that fit, learn to make them at home, and see how much
caffeine you had today.

| Menu | Coffee | Finder | Caffeine diary |
| --- | --- | --- | --- |
| ![Menu](docs/screenshots/home.png) | ![Coffee](docs/screenshots/coffee.png) | ![Finder](docs/screenshots/finder.png) | ![Diary](docs/screenshots/diary.png) |

## Features

- **Menu:** coffees by brand, with search, favourites and your own ratings.
- **Find my coffee:** describe a mood, and AI picks three coffees from the menu.
  Without the backend or internet, simple rules in the app do it, and the screen
  says which one it was.
- **Make it at home:** a recipe for each drink.
- **Caffeine diary:** tap "I drank this" to see today's total against the
  [FDA guideline](https://www.fda.gov/consumers/consumer-updates/spilling-beans-how-much-caffeine-too-much)
  of 400 mg, and the last seven days.
- **Cart and orders:** quantities, total and order history. Orders are a demo:
  there is no shop and no payment.
- **Coffee in shops:** packaged coffees with ingredients, from Open Food Facts.
- **Account:** kept on the device only, with a hashed password. Deleting it
  removes all of its data.
- Layouts for phones, tablets and the web. All but the packaged coffees and the
  AI works offline.

## Run it

You need Flutter 3.50.4 or newer (stable). No accounts or keys are needed.

```sh
flutter pub get
flutter run
```

To turn on AI, deploy the small server in [backend/](backend/README.md), copy
`config/app.example.json` to `config/app.json`, and put the server's address in
it. That file must never hold a secret, because its values end up in the app.

```sh
flutter run --dart-define-from-file=config/app.json
```

## How it is built

```text
lib/
  app/        App widget and all dependencies in one file
  core/       Shared code: database, network, errors, theme, widgets
  features/   One folder per feature
    cart/
      domain/        Models and the repository interface
      data/          SQLite
      presentation/  BLoC, pages and widgets
backend/      Cloudflare Worker that holds the AI key
```

Screens talk to BLoCs, and BLoCs talk to repository interfaces. Only the `data`
folders know about SQLite or a web API.

| Decision | Reason |
| --- | --- |
| One `UserDataBloc` base class for cart, favourites, ratings and diary | They all load, change and reload the user's data. Events run one at a time, so quick taps cannot overwrite each other. |
| SQLite on every platform | One set of queries. In the browser it runs as WebAssembly. |
| Rows point at the user with `ON DELETE CASCADE` | Deleting an account cannot leave data behind. |
| Passwords hashed with PBKDF2 and a salt | A copy of the database does not reveal them. |
| The AI may only answer with ids from the menu | The server and the app both check, so it cannot invent a coffee. |
| The app adds up the caffeine, not the AI | Sums that matter should not depend on a guess. |

| Service | Used for | Limits to know |
| --- | --- | --- |
| [Open Food Facts](https://openfoodfacts.github.io/openfoodfacts-server/api/) | Packaged coffees | No key. 10 searches a minute, so answers are kept for a week. Uses API v2, because v3 has no search yet. |
| [Gemini](https://ai.google.dev/gemini-api/docs/structured-output) | Coffee finder | Google can use free-tier text to improve its products. |

Caffeine amounts are estimates for the recipes, based on
[Mayo Clinic](https://www.mayoclinic.org/healthy-lifestyle/nutrition-and-healthy-eating/in-depth/caffeine/art-20049372)
figures.

## Tests

```sh
flutter analyze
flutter test
cd backend && npm ci && npm test
```

The integration test runs the whole app with its real database. On a phone or
emulator: `flutter test integration_test`. In Chrome, with ChromeDriver on port
4444:

```sh
flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/app_test.dart -d web-server --browser-name=chrome
```

GitHub Actions runs all of these on every push, and builds an Android APK that
you can download from the run.

After an update of `sqflite_common_ffi_web`, run
`dart run sqflite_common_ffi_web:setup --force` to renew the two database files
in `web/`.

## Release

See [docs/RELEASE.md](docs/RELEASE.md).

Brand names and logos belong to their owners. This is a learning project and is
not connected to them.
