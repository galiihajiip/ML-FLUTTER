# Contributing

Thank you for considering contributing to Food Recognizer!

## Development Setup

1. Install [Flutter](https://flutter.dev/docs/get-started/install) (stable channel)
2. Clone the repository
3. Run lutter pub get
4. Run the app with lutter run --dart-define=GEMINI_API_KEY=<your_key>

## Code Style

- Follow [Dart effective style guide](https://dart.dev/guides/language/effective-dart/style)
- Run lutter analyze before submitting a PR
- Ensure all tests pass with lutter test

## Pull Request Guidelines

- Keep PRs focused on a single change
- Write clear commit messages following [Conventional Commits](https://www.conventionalcommits.org/)
- Add tests for new features or bug fixes

## Project Structure

`
lib/
  core/       - Shared config, error types, utilities
  data/       - Models, services, repositories
  presentation/ - UI controllers, pages, widgets
`
"@
Set-Content -Path "CONTRIBUTING.md" -Value name: Flutter CI

on:
  push:
    branches: [ main, master ]
  pull_request:
    branches: [ main, master ]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.x'
          channel: 'stable'
      - name: Install dependencies
        run: flutter pub get
      - name: Analyze code
        run: flutter analyze
      - name: Run tests
        run: flutter test
git add CONTRIBUTING.md
GitCommit "docs: add CONTRIBUTING.md with setup and PR guidelines"

# 31. Tambah CHANGELOG.md
name: Flutter CI

on:
  push:
    branches: [ main, master ]
  pull_request:
    branches: [ main, master ]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.x'
          channel: 'stable'
      - name: Install dependencies
        run: flutter pub get
      - name: Analyze code
        run: flutter analyze
      - name: Run tests
        run: flutter test = @"
# Changelog

All notable changes to this project will be documented in this file.

## [Unreleased]

### Added
- Local TFLite food classifier with 101 food categories
- Real-time live camera detection via CameraX
- Gemini AI nutrition estimation (requires --dart-define=GEMINI_API_KEY=...)
- TheMealDB recipe lookup with multi-candidate fallback search
- Offline-first architecture (only Gemini requires internet)
- Image picker with crop support (camera + gallery)
- Custom sealed LoadState for fine-grained async state management
- Background inference isolate for non-blocking UI
