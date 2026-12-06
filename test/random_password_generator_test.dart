import 'dart:math';

import 'package:random_password_generator/random_password_generator.dart';
import 'package:test/test.dart';

void main() {
  final generator = RandomPasswordGenerator();
  const lower = RandomPasswordGenerator.lowerCaseLetters;
  const upper = RandomPasswordGenerator.upperCaseLetters;
  const digits = RandomPasswordGenerator.digits;
  const special = RandomPasswordGenerator.specialCharacters;

  bool containsAny(String s, String set) => s.split('').any(set.contains);
  bool onlyFrom(String s, String set) => s.split('').every(set.contains);

  group('randomPassword', () {
    test('defaults to 8 lowercase letters', () {
      final p = generator.randomPassword();
      expect(p.length, 8);
      expect(onlyFrom(p, lower), isTrue);
    });

    test('respects length (int and double)', () {
      expect(generator.randomPassword(passwordLength: 20).length, 20);
      expect(generator.randomPassword(passwordLength: 12.0).length, 12);
      expect(generator.randomPassword(passwordLength: 1).length, 1);
    });

    test('falls back to lowercase when every set is disabled', () {
      final p = generator.randomPassword(letters: false, passwordLength: 30);
      expect(onlyFrom(p, lower), isTrue);
    });

    test('always contains every enabled set', () {
      for (var i = 0; i < 500; i++) {
        final p = generator.randomPassword(
          uppercase: true,
          numbers: true,
          specialChar: true,
          passwordLength: 4,
        );
        expect(p.length, 4);
        expect(containsAny(p, lower), isTrue, reason: p);
        expect(containsAny(p, upper), isTrue, reason: p);
        expect(containsAny(p, digits), isTrue, reason: p);
        expect(containsAny(p, special), isTrue, reason: p);
      }
    });

    test('uses only enabled sets', () {
      final p = generator.randomPassword(
          letters: false, numbers: true, passwordLength: 50);
      expect(onlyFrom(p, digits), isTrue);
    });

    test('customSpecialChars replaces the default symbols', () {
      final p = generator.randomPassword(
        letters: false,
        specialChar: true,
        customSpecialChars: '-_',
        passwordLength: 40,
      );
      expect(onlyFrom(p, '-_'), isTrue);
    });

    test('excludeAmbiguous removes look-alike characters', () {
      for (var i = 0; i < 100; i++) {
        final p = generator.randomPassword(
          uppercase: true,
          numbers: true,
          excludeAmbiguous: true,
          passwordLength: 64,
        );
        expect(containsAny(p, RandomPasswordGenerator.ambiguousCharacters),
            isFalse);
      }
    });

    test('rejects invalid arguments', () {
      expect(() => generator.randomPassword(passwordLength: 0),
          throwsArgumentError);
      expect(() => generator.randomPassword(passwordLength: -5),
          throwsArgumentError);
      expect(
          () => generator.randomPassword(
              specialChar: true, customSpecialChars: ''),
          throwsArgumentError);
    });

    test('is deterministic with a seeded Random', () {
      String gen() => RandomPasswordGenerator(random: Random(42))
          .randomPassword(uppercase: true, numbers: true, passwordLength: 16);
      expect(gen(), gen());
    });
  });

  group('checkPassword', () {
    test('empty password scores 0', () {
      expect(generator.checkPassword(password: ''), 0.0);
    });

    test('score is between 0 and 1', () {
      for (final p in ['a', 'hello', 'Hello123', r'C0mpl3x!Pa$$w0rd#2024']) {
        final s = generator.checkPassword(password: p);
        expect(s, inInclusiveRange(0.0, 1.0));
      }
    });

    test('longer and more varied passwords score higher', () {
      final weak = generator.checkPassword(password: 'hello');
      final good = generator.checkPassword(password: 'Hello1234');
      final strong = generator.checkPassword(password: r'Xk9#mP2$vL7!qR4&');
      expect(weak, lessThan(0.3));
      expect(good, greaterThan(weak));
      expect(strong, greaterThan(0.7));
    });
  });
}
