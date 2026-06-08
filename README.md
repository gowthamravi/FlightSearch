# FlightSearch

A SwiftUI-based iOS application for searching one-way flights using MVVM architecture.

<!-- ci: smoke test for PR build workflow -->

## Overview

FlightSearch is a modern iOS app that allows users to search for flights, select airports, manage passenger counts, and view flight options. Built with SwiftUI and following the MVVM (Model-View-ViewModel) architectural pattern with a feature-based folder structure.

## Features

- Flight Search: Search for one-way and round-trip flights
- Airport Selection: Browse and search airports worldwide
- Passenger Management: Select adults, teens, children, and infants
- Date Selection: Choose departure dates with an intuitive calendar
- Modern UI: Clean, user-friendly interface built with SwiftUI
- MVVM Architecture: Scalable and maintainable code structure

## Project Structure

```
FlightSearch/
├── App/
│   └── FlightSearchApp.swift
├── Features/
│   ├── FlightSearch/
│   │   ├── Models/
│   │   ├── Views/
│   │   └── ViewModels/
│   ├── Stations/
│   │   ├── Models/
│   │   ├── Views/
│   │   └── ViewModels/
│   ├── Passenger/
│   │   └── Views/
│   └── Flights/
│       ├── Models/
│       ├── Views/
│       └── Repositories/
├── Core/
│   ├── Extensions/
│   ├── Networking/
│   └── UI/
└── Resources/
    ├── Assets.xcassets
    └── airport.json
```

## Getting Started

### Prerequisites

- Xcode 15.0 or later
- iOS 16.0 or later
- Swift 5.9 or later

### Installation

1. Clone the repository:
```bash
git clone https://github.com/gowthamravi/FlightSearch.git
cd FlightSearch
```

2. Set up API credentials:
```bash
cp FlightSearch/Config.swift.template FlightSearch/Config.swift
# Edit Config.swift and add your API keys
```

3. Open and build:
```bash
open FlightSearch.xcodeproj
# Xcode will resolve SPM dependencies automatically
```

### API Configuration

The `Config.swift` file (gitignored) contains all API credentials:

| Service | Purpose | Get Token From |
|---------|---------|----------------|
| RapidAPI | Flight search API | https://rapidapi.com |
| Jira | Task tracking | Atlassian API tokens |
| Figma | Design references | Figma account settings |
| GitHub | Git operations | GitHub developer settings |

**Never commit `Config.swift` to version control.**

## Building & Testing

```bash
# Build
xcodebuild -project FlightSearch.xcodeproj -scheme FlightSearch build

# Run in simulator
xcodebuild -project FlightSearch.xcodeproj -scheme FlightSearch \
  -destination 'platform=iOS Simulator,name=iPhone 15' build

# Run tests
xcodebuild test -project FlightSearch.xcodeproj -scheme FlightSearch \
  -destination 'platform=iOS Simulator,name=iPhone 15'

# Clean
xcodebuild -project FlightSearch.xcodeproj -scheme FlightSearch clean
```

## Development Workflow

### Branch Naming

- `feature/FS-XXX-description` - New features
- `bugfix/FS-XXX-description` - Bug fixes
- `hotfix/FS-XXX-description` - Urgent fixes
- `refactor/FS-XXX-description` - Code improvements

### Workflow Steps

1. **Create branch** from `main`
2. **Develop** following MVVM architecture
3. **Test** - write unit tests (80% coverage target)
4. **Build** - ensure no errors/warnings
5. **Screenshot** - capture UI changes
6. **PR** - create pull request with description

## Architecture

### MVVM Pattern

- **Models**: Data structures (Codable, Identifiable)
- **Views**: SwiftUI views (UI only, no business logic)
- **ViewModels**: Business logic, state management (ObservableObject)

### Repository Pattern

- `FlightRepository`: Flight search operations
- `StationRepository`: Airport data access

## Dependencies

Managed via Swift Package Manager:

- **ServiceHandler** (1.0.1) - Networking layer
- **ActivityIndicatorView** (1.1.1) - Loading indicators
- **SwiftMacros** - Custom macros
- **CodingKeysGenerator** (0.1.4) - Codable support

## Code Guidelines

- Follow Swift API Design Guidelines
- Use meaningful variable names
- Keep functions small and focused
- No force-unwrapping optionals
- Write self-documenting code (minimal comments)
- Support iOS 16.0+ baseline

## Documentation

- **[CLAUDE.md](CLAUDE.md)** - Claude Code project instructions
- **[.github/AGENT_WORKFLOW.md](.github/AGENT_WORKFLOW.md)** - AI agent task workflow

## License

Copyright 2023 Gowtham Ravikumar. All rights reserved.
