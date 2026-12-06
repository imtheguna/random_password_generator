# random_password_generator

Generate cryptographically secure random passwords and estimate password
strength. Pure Dart, so it works in Flutter (Android, iOS, web, desktop) as
well as command-line and server apps.

## Features

- Uses `Random.secure()` for generation.
- Guarantees at least one character from every set you enable.
- Optional custom symbol set and exclusion of look-alike characters
  (`l`, `I`, `1`, `O`, `0`, `o`).
- Simple strength score from `0.0` (weak) to `1.0` (strong).

## Installation

```sh
dart pub add random_password_generator
# or
flutter pub add random_password_generator
```

## Usage

```dart
import 'package:random_password_generator/random_password_generator.dart';

final generator = RandomPasswordGenerator();

final password = generator.randomPassword(
  letters: true,        // a-z (default: true)
  uppercase: true,      // A-Z (default: false)
  numbers: true,        // 0-9 (default: false)
  specialChar: true,    // @#=+!£$%&?[](){} (default: false)
  passwordLength: 16,   // default: 8
);

final strength = generator.checkPassword(password: password);

if (strength < 0.3) {
  print('This password is weak');
} else if (strength < 0.7) {
  print('This password is good');
} else {
  print('This password is strong');
}
```

### More options

```dart
// Use your own symbols.
generator.randomPassword(specialChar: true, customSpecialChars: '-_.');

// Leave out characters that are easy to misread.
generator.randomPassword(uppercase: true, numbers: true, excludeAmbiguous: true);
```

If every set is disabled, lowercase letters are used. A `passwordLength`
below 1 throws an `ArgumentError`.

## Example

![screenshot](https://user-images.githubusercontent.com/58139175/102992029-78181600-4540-11eb-8f96-1018e0711ea2.png?raw=true)

See [example/lib/main.dart](example/lib/main.dart) for a complete Flutter app.
