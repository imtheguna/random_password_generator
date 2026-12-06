/// Generate cryptographically secure random passwords and estimate
/// password strength.
library;

import 'dart:math';

/// Generates random passwords and estimates password strength.
///
/// ```dart
/// final generator = RandomPasswordGenerator();
/// final password = generator.randomPassword(
///   letters: true,
///   uppercase: true,
///   numbers: true,
///   specialChar: true,
///   passwordLength: 16,
/// );
/// final strength = generator.checkPassword(password: password); // 0.0 – 1.0
/// ```
class RandomPasswordGenerator {
  /// Creates a generator.
  ///
  /// [random] defaults to [Random.secure]. Only pass a different source for
  /// testing: a non-secure [Random] produces predictable passwords.
  RandomPasswordGenerator({Random? random})
      : _random = random ?? Random.secure();

  final Random _random;

  /// Lowercase letters used when `letters` is enabled.
  static const String lowerCaseLetters = 'abcdefghijklmnopqrstuvwxyz';

  /// Uppercase letters used when `uppercase` is enabled.
  static const String upperCaseLetters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

  /// Digits used when `numbers` is enabled.
  static const String digits = '0123456789';

  /// Symbols used when `specialChar` is enabled (unless overridden).
  static const String specialCharacters = r'@#=+!£$%&?[](){}';

  /// Characters that are easy to confuse when read or typed.
  static const String ambiguousCharacters = 'Il1O0o';

  /// Returns a random password of [passwordLength] characters.
  ///
  /// Each enabled character set is guaranteed to appear at least once, as
  /// long as [passwordLength] is at least the number of enabled sets.
  /// If every set is disabled, lowercase letters are used.
  ///
  /// * [customSpecialChars] replaces [specialCharacters] when `specialChar`
  ///   is enabled.
  /// * [excludeAmbiguous] removes [ambiguousCharacters] (such as `l`, `1`,
  ///   `O` and `0`) from every set.
  ///
  /// Throws an [ArgumentError] if [passwordLength] rounds to less than 1, or
  /// if [customSpecialChars] is empty.
  String randomPassword({
    bool letters = true,
    bool uppercase = false,
    bool numbers = false,
    bool specialChar = false,
    num passwordLength = 8,
    String? customSpecialChars,
    bool excludeAmbiguous = false,
  }) {
    final length = passwordLength.round();
    if (length < 1) {
      throw ArgumentError.value(
          passwordLength, 'passwordLength', 'must be at least 1');
    }
    if (customSpecialChars != null && customSpecialChars.isEmpty) {
      throw ArgumentError.value(
          customSpecialChars, 'customSpecialChars', 'must not be empty');
    }

    if (!letters && !uppercase && !numbers && !specialChar) {
      letters = true;
    }

    String clean(String chars) => excludeAmbiguous
        ? chars.split('').where((c) => !ambiguousCharacters.contains(c)).join()
        : chars;

    final sets = <String>[
      if (letters) clean(lowerCaseLetters),
      if (uppercase) clean(upperCaseLetters),
      if (numbers) clean(digits),
      if (specialChar) clean(customSpecialChars ?? specialCharacters),
    ].where((s) => s.isNotEmpty).toList();

    if (sets.isEmpty) {
      throw ArgumentError('No characters left to choose from after removing '
          'ambiguous characters.');
    }

    final allowed = sets.join();
    final chars = <String>[];

    // One character from each enabled set (shuffled so the guaranteed ones
    // don't always come from the same sets when length < sets.length).
    final shuffledSets = List.of(sets)..shuffle(_random);
    for (final set in shuffledSets.take(length)) {
      chars.add(_pick(set));
    }
    while (chars.length < length) {
      chars.add(_pick(allowed));
    }
    chars.shuffle(_random);
    return chars.join();
  }

  String _pick(String chars) => chars[_random.nextInt(chars.length)];

  /// Estimates the strength of [password] as a value from 0.0 (weak) to
  /// 1.0 (strong).
  ///
  /// As a rule of thumb: below 0.3 is weak, below 0.7 is good, otherwise
  /// strong. Returns 0.0 for an empty password.
  double checkPassword({required String password}) {
    if (password.isEmpty) return 0.0;

    double bonus;
    if (RegExp(r'^[a-z]*$').hasMatch(password)) {
      bonus = 1.0;
    } else if (RegExp(r'^[a-z0-9]*$').hasMatch(password)) {
      bonus = 1.2;
    } else if (RegExp(r'^[a-zA-Z]*$').hasMatch(password)) {
      bonus = 1.3;
    } else if (RegExp(r'^[a-z\-_!?]*$').hasMatch(password)) {
      bonus = 1.3;
    } else if (RegExp(r'^[a-zA-Z0-9]*$').hasMatch(password)) {
      bonus = 1.5;
    } else {
      bonus = 1.8;
    }

    final x = password.length * bonus;
    return 1.0 / (1.0 + exp(-((x / 3.0) - 4.0)));
  }
}
