## 0.3.0

* Supports Dart 3 and current Flutter versions (SDK constraint was `<3.0.0`).
* Now a pure Dart package with no Flutter dependency; works in Dart CLI and
  server apps too.
* Fix: every enabled character set is now guaranteed to appear in the
  generated password.
* `passwordLength` now accepts an `int` as well as a `double`.
* Throws `ArgumentError` when `passwordLength` is less than 1 (it used to
  return an empty string).
* New `customSpecialChars` and `excludeAmbiguous` options.
* New optional `random` constructor argument for deterministic tests.
* Character sets are exposed as public constants.
* Real unit tests, lints, updated README and a rewritten example app.

## [0.2.0] - Release

* Migrated to Null Safety.

## [0.1.4] - Release

* Bug fixes.
* Comments added.

## [0.1.3] - Release

* Bug fixes.

## [0.1.2] - Release

* Bug fixes.
* Removed debug message.

## [0.1.1] - Release

* Bug fixes.

## [0.1.0] - Release

* A password generator library written in dart.

## [0.0.1] - Release

* A password generator library written in dart.