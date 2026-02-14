# Hermes

A Hermes application built with Flutter.

## Table of Contents
- [Prerequisites](#prerequisites)
- [First Time Setup](#first-time-setup)
- [Code Generation (Important!)](#code-generation-important)
- [Running the Application](#running-the-application)
- [Development Workflow](#development-workflow)
- [Monorepo Management](#monorepo-management)
- [Project Structure](#project-structure)

## Prerequisites

Before you begin, ensure you have the following installed:

### 1. Flutter SDK
- Install Flutter SDK (version 3.35.7 or later)
- Visit [Flutter Getting Started](https://docs.flutter.dev/get-started/install)
- Verify installation: `flutter doctor`

### 2. Development Tools
- **VS Code** (recommended): https://code.visualstudio.com/
  - Install Flutter extension
  - Install Dart extension

### 3. Platform Setup
- **iOS Development** (macOS only): [iOS Setup Guide](https://docs.flutter.dev/platform-integration/ios/setup)
  - Xcode
  - CocoaPods
- **Android Development**: [Android Setup Guide](https://docs.flutter.dev/platform-integration/android/setup)
  - Android Studio
  - Android SDK

### 4. Melos (Monorepo Management)
This project uses Melos to manage multiple packages. Install it globally:

```bash
dart pub global activate melos
```

Add Dart global packages to your PATH (add to `~/.zshrc` or `~/.bashrc`):
```bash
export PATH="$PATH:$HOME/.pub-cache/bin"
```

Reload your shell:
```bash
source ~/.zshrc  # or source ~/.bashrc
```

Verify installation:
```bash
melos --version
```

## First Time Setup

Follow these steps in order:

### 1. Clone the Repository
```bash
git clone <repository-url>
cd hermes
```

### 2. Bootstrap the Workspace
This will get dependencies for all packages:
```bash
melos bootstrap
```

### 3. Configure Environment Variables
Configure your GitHub API token for authentication:

**Option 1: Using .env file (Recommended)**
1. Navigate to the core package:
   ```bash
   cd packages/core
   ```
2. Copy the example environment file:
   ```bash
   cp .env.example .env
   ```
3. Edit `.env` and replace `your_github_personal_access_token_here` with your actual GitHub token
4. Return to project root:
   ```bash
   cd ../..
   ```

**Option 2: Edit .env directly**
1. Open `packages/core/.env`
2. Set your GitHub token:
   ```
   GITHUB_BASE_URL=https://api.github.com/graphql
   GITHUB_TOKEN=ghp_YourActualTokenHere
   ```

**Creating a GitHub Personal Access Token:**
1. Go to https://github.com/settings/tokens
2. Click "Generate new token" (classic)
3. Give it a descriptive name (e.g., "Hermes Development")
4. Select scopes: `public_repo` or `repo` (for searching users)
5. Click "Generate token"
6. Copy the token and paste it into your `.env` file

⚠️ **Important:** Never commit your `.env` file to git. It's already in `.gitignore`.

### 4. Generate Required Code ⚠️ IMPORTANT
**Generated files are NOT committed to git.** You MUST generate them locally:

```bash
melos run build_runner --no-select
```

This generates:
- Riverpod providers (`*.g.dart`)
- Freezed models (`*.freezed.dart`)
- GraphQL types (`*.graphql.dart`)
- Router code (`router.g.dart`)
- Internationalization (`strings*.g.dart`)

**Without this step, the project will not compile!**

## Code Generation (Important!)

### When to Regenerate Code

You MUST regenerate code in these situations:

1. **After cloning the repository** (first time)
2. **After pulling changes** that affect:
   - Models with `@freezed` annotation
   - Providers with `@riverpod` annotation
   - GraphQL schema or queries
   - Internationalization files
3. **When switching branches** with code generation changes
4. **After modifying** any files that use code generation

### Regeneration Commands

**One-time generation:**
```bash
melos run build_runner --no-select
```

**Watch mode** (auto-regenerates on file changes):
```bash
melos run build_runner:watch --no-select
```

Press `Ctrl+C` to stop watch mode.

### Troubleshooting Code Generation

If you encounter build errors:

1. **Clean and regenerate:**
   ```bash
   melos clean
   melos bootstrap
   melos run build_runner --no-select
   ```

2. **Force regeneration:**
   ```bash
   melos exec -- flutter clean
   melos bootstrap
   melos run build_runner --no-select
   ```

## Running the Application

### Using VS Code

1. Open the project in VS Code
2. Press `Command + Shift + P` (macOS) or `Ctrl + Shift + P` (Windows/Linux)
3. Type "Flutter: Select Device" and choose your device/emulator
4. Press `F5` or click "Run and Debug" in the sidebar
5. Select "Flutter" from the debug configurations

### Using Command Line

```bash
# List available devices
flutter devices

# Run on a specific device
flutter run -d <device-id>

# Run in debug mode (default)
flutter run

# Run in profile mode (for performance testing)
flutter run --profile

# Run in release mode (optimized)
flutter run --release
```

## Development Workflow

### Common Commands

```bash
# Get dependencies for all packages
melos run get

# Run code generation
melos run build_runner --no-select

# Format all code
melos run format

# Analyze code (linting)
melos run analyze

# Clean all packages
melos run clean
```

## Monorepo Management

This project uses **Melos** to manage multiple packages.

### Package Structure

```
hermes/
├── lib/                      # Main app
├── packages/
│   ├── core/                # Core functionality & Flux architecture
│   ├── data/                # Data layer (API, GraphQL, storage)
│   ├── ui/                  # Shared UI components & theme
│   └── feature/
│       ├── home/            # Home feature
│       └── login/           # Login feature
```

### Available Melos Commands

```bash
# List all packages
melos list

# Bootstrap workspace (get dependencies)
melos bootstrap

# Get dependencies for all packages
melos run get

# Run build_runner on all packages
melos run build_runner --no-select

# Watch mode for code generation
melos run build_runner:watch --no-select

# Analyze all packages
melos run analyze

# Format all code
melos run format

# Clean all packages
melos run clean
```
