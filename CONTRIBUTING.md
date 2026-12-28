# Contributing

## Setup

Use Flutter/Dart 3.13.3 or newer and run `flutter pub get` or `dart pub get`
inside the package you are changing.

## Validation

Before submitting a change:

```sh
dart format .
dart analyze
dart test
```

For Flutter packages, use `flutter format` equivalent Dart formatting and run
`flutter analyze` plus `flutter test`.

## Guidelines

- Keep package boundaries and path dependencies consistent.
- Add or update tests for behavioral changes.
- Do not commit credentials, local SDK paths, build output, or IDE files.
- Use generated test goldens only after reviewing the rendered UI changes.
