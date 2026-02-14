# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Hermes** - A Hermes application built with Flutter.

## Project Structure

This is a Flutter monorepo organized into separate packages, managed with **Melos**:

- Root directory - Main Flutter application entry point
- `packages/` - Directory containing all packages:
  - `packages/ui/` - Shared UI package containing theme definitions and common UI components
  - `packages/core/` - Core package containing the Flux architecture implementation
  - `packages/data/` - Data layer package (API, GraphQL, storage)
  - `packages/feature/home/` - Home feature module
  - `packages/feature/login/` - Login feature module (uses Riverpod and Freezed)

Each package has its own `pubspec.yaml` and can be developed independently. The main app (in root) references local packages using path dependencies.

### Melos Workspace

The project uses Melos 7.3.0 for monorepo management. The workspace is configured in the root `pubspec.yaml` under the `workspace:` and `melos:` sections.

## Development Commands

### Melos Commands (Recommended)

**IMPORTANT:** Always use Melos commands for managing the monorepo. Melos is installed globally and must be in your PATH.

#### Setup
Ensure Melos is installed and in your PATH:
```bash
# Install globally
dart pub global activate melos

# Add to PATH (add to ~/.zshrc or ~/.bashrc)
export PATH="$PATH:$HOME/.pub-cache/bin"
```

#### Monorepo Management
```bash
# List all packages in workspace
melos list

# Bootstrap workspace (link all packages)
melos bootstrap

# Get dependencies for all packages
melos run get

# Clean all packages
melos run clean
```

#### Code Generation
```bash
# Run build_runner on all packages that use it (core, data, login, root)
melos run build_runner --no-select

# Watch mode for continuous code generation
melos run build_runner:watch --no-select
```

**Note:** Always use the `--no-select` flag with build_runner commands to avoid interactive prompts.

#### Code Quality
```bash
# Run flutter analyze on all packages
melos run analyze

# Format all Dart files in workspace
melos run format
```

### Running the Application

From the root directory:
```bash
flutter run
```

For specific build modes:
```bash
flutter run --profile  # Profile mode
flutter run --release  # Release mode
```

### Testing

Run tests using Melos (runs tests in all packages):
```bash
melos exec -- flutter test
```

Or run tests in a specific package:
```bash
cd packages/ui
flutter test
```

### Building

Build for different platforms:
```bash
flutter build apk          # Android APK
flutter build appbundle    # Android App Bundle
flutter build ios          # iOS
flutter build macos        # macOS
flutter build web          # Web
```

## Architecture

### State Management

This project uses **two different state management approaches**:

1. **Flux Architecture** (in `packages/core/` package):
   - Custom Flux implementation with `Dispatcher`, `EventStore`, and `ActionCreator`
   - `Dispatcher` is a singleton that manages event distribution to stores
   - `EventStore<T>` is an abstract class extending `ChangeNotifier` for reactive state
   - `ActionCreator` is an abstract class for creating and dispatching actions
   - All actions extend `EventAction` base class
   - Stores subscribe to the dispatcher and react to specific actions via `onAction()`

2. **Riverpod + Hooks** (in `packages/feature/login/` package):
   - Uses `hooks_riverpod` for state management
   - Uses `flutter_hooks` for lifecycle management
   - Code generation via `riverpod_generator` and `freezed`
   - Requires running `build_runner` for generated code

When creating new features, decide which state management approach to use based on team preferences and feature requirements. The Flux implementation is in `packages/core/`, while Riverpod is only used in the login feature.

### Theme System

The theme system is centralized in the `packages/ui` package:
- `packages/ui/lib/theme/theme.dart` - Main theme definitions (`hermesLightTheme`, `hermesDarkTheme`)
- `packages/ui/lib/theme/colors.dart` - Color definitions including `seedColor`

The main app imports and applies the theme in `lib/main.dart`:
```dart
import 'package:ui/theme/theme.dart';

MaterialApp(
  theme: hermesLightTheme,
  darkTheme: hermesDarkTheme,
  ...
)
```

### Package Dependencies

The main app declares local package dependencies in `pubspec.yaml`:
```yaml
dependencies:
  ui:
    path: packages/ui
  home:
    path: packages/feature/home
```

When adding new features or packages, follow this pattern to maintain the monorepo structure.

### Feature Modules

Feature modules live under `packages/feature/` directory. Each feature is a separate Flutter package that can contain:
- UI components specific to that feature
- Business logic
- Models and services
- Tests

The `packages/feature/home` feature contains basic structure, while the `packages/feature/login` feature demonstrates a more complete implementation using Riverpod, Freezed, and code generation.

## Environment

- Flutter: 3.35.7 (stable channel)
- Dart: 3.9.2
- SDK constraint: `^3.9.2`
- Melos: 7.3.0

## Melos Configuration

The Melos configuration is defined in the root `pubspec.yaml`:

```yaml
workspace:
  - packages/core
  - packages/data
  - packages/feature/home
  - packages/feature/login
  - packages/ui

melos:
  useRootAsPackage: true
  command:
    bootstrap:
      runPubGetInParallel: true
  scripts:
    # All available scripts listed above
```

### Key Melos Features

1. **Workspace Management**: All packages are automatically detected via the `workspace` field
2. **Parallel Execution**: Commands run with appropriate concurrency (1 for pub get, 5 for watch)
3. **Package Filtering**: `build_runner` only runs on packages that depend on it
4. **No Manual Navigation**: No need to `cd` into package directories
5. **Consistent Commands**: Same commands work across all packages

### Tips for Using Melos

- **IMPORTANT:** After cloning the repository, run:
  ```bash
  melos bootstrap
  melos run build_runner --no-select
  ```
  Generated files are not committed and must be regenerated locally.
- Use `melos run get` instead of `flutter pub get` to update all packages
- For build_runner commands, always add `--no-select` flag
- Run `melos list` to see all packages in the workspace
- Check available scripts with `melos run --list`

### Generated Files

**Generated files are NOT committed to version control.** The following files are excluded from git:
- `*.g.dart` - Code generated by build_runner (riverpod, json_serializable, etc.)
- `*.freezed.dart` - Code generated by freezed
- `*.gr.dart` - Code generated by auto_route
- `**/graphql/*.graphql.dart` - GraphQL generated code
- `**/i18n/strings*.g.dart` - Internationalization generated code

Every developer must run `melos run build_runner --no-select` after cloning or when switching branches to regenerate these files.
