# CleanMac

A comprehensive macOS disk cleanup utility built with Flutter. Analyze disk usage, find large files, and safely clean up unnecessary files.

## Features

- **Dashboard** - Overview of disk usage with visual charts
- **Smart Clean** - Automatically detects cleanable items (caches, logs, build artifacts) with risk levels (safe/moderate/caution)
- **Disk Scanner** - Navigate through directories and see what's taking up space
- **Large Files** - Find and manage large files with customizable size filters
- **Dual Language** - Turkish and English interface

## Requirements

- macOS 10.13 or later
- [Flutter SDK](https://docs.flutter.dev/get-started/install/macos) 3.11+

## Installation & Usage

### Option 1: Download Release (Easiest)

1. Go to [Releases](../../releases) page
2. Download the latest `.dmg` or `.zip` file
3. Drag `CleanMac.app` to your Applications folder
4. Open the app

> **Note:** On first launch, macOS may show a security warning. Go to **System Settings > Privacy & Security** and click **Open Anyway**.

### Option 2: Build from Source

```bash
# 1. Clone the repository
git clone https://github.com/turgutsonmez/clean_mac.git
cd clean_mac

# 2. Install dependencies
flutter pub get

# 3. Run in debug mode
flutter run -d macos

# 4. Or build a release version
flutter build macos

# The built app will be at:
# build/macos/Build/Products/Release/clean_mac.app
```

## Project Structure

The project follows **Clean Architecture** with feature-first organization:

```
lib/
├── core/               # Shared utilities, theme, localization, widgets
│   ├── error/          # Failure and exception classes
│   ├── l10n/           # Localization (TR/EN)
│   ├── theme/          # App theme and colors
│   ├── utils/          # File size formatter, cleanable categories
│   └── widgets/        # Shared widgets (risk badge, confirm dialog)
├── di/                 # Dependency injection (GetIt)
├── features/
│   ├── dashboard/      # Disk usage overview
│   ├── smart_clean/    # Automated cleanup suggestions
│   ├── scanner/        # Directory scanner
│   └── large_files/    # Large file finder
└── main.dart           # App entry point
```

Each feature follows the Clean Architecture layers:
```
feature/
├── domain/             # Entities, repository interfaces, use cases
├── data/               # Repository implementations, data sources
└── presentation/       # BLoC, pages, widgets
```

## Tech Stack

- **Flutter** - Cross-platform UI framework (macOS target)
- **flutter_bloc** - State management
- **GetIt** - Dependency injection
- **Dartz** - Functional programming (Either type)
- **macos_ui** - Native macOS look and feel
- **fl_chart** - Charts and visualizations
- **Method Channels** - Native Swift integration for disk operations

## Testing

```bash
# Run all 221 tests
flutter test

# Run with verbose output
flutter test --reporter expanded
```

## Contributing

Pull requests are welcome. For major changes, please open an issue first to discuss what you would like to change.

## License

[MIT](LICENSE)
