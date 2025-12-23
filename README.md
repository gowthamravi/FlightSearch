# FlightSearch

A SwiftUI-based iOS application for searching one-way flights using MVVM architecture.

## Overview

FlightSearch is a modern iOS app that allows users to search for flights, select airports, manage passenger counts, and view flight options. Built with SwiftUI and following the MVVM (Model-View-ViewModel) architectural pattern with a feature-based folder structure.

## Features

- ✈️ **Flight Search**: Search for one-way and round-trip flights
- 🌍 **Airport Selection**: Browse and search airports worldwide
- 👥 **Passenger Management**: Select adults, teens, children, and infants
- 📅 **Date Selection**: Choose departure dates with an intuitive calendar
- 🎨 **Modern UI**: Clean, user-friendly interface built with SwiftUI
- 🏗️ **MVVM Architecture**: Scalable and maintainable code structure

## Project Structure

```
FlightSearch/
├── Features/              # Feature modules (MVVM)
│   ├── FlightSearch/     # Main search feature
│   ├── Stations/         # Airport selection
│   ├── Passenger/        # Passenger selection
│   └── Flights/          # Flight results
├── Data/                  # Data layer
│   ├── Repositories/     # Data access
│   └── Services/         # API services
├── Core/                  # Shared utilities
│   ├── Extensions/
│   ├── Networking/
│   └── UI/
└── Resources/            # Assets and data files
```

## Getting Started

### Prerequisites

- Xcode 15.0 or later
- iOS 16.0 or later
- Swift 5.9 or later
- Ruby (for automation scripts)

### Installation

1. Clone the repository:
```bash
git clone https://github.com/gowthamravi/FlightSearch.git
cd FlightSearch
```

2. Install dependencies (SPM will resolve automatically):
```bash
open FlightSearch.xcodeproj
```

3. Set up API credentials:
```bash
cp FlightSearch/Config.swift.template FlightSearch/Config.swift
# Edit Config.swift and add your API keys
```

4. Build and run:
```bash
./workflow.sh run
```

## Development Workflow

### Quick Start with New Ticket

```bash
# 1. Create feature branch
./workflow.sh create-branch FS-123 add-profile-screen

# 2. Create feature structure
ruby create_feature.rb Profile --with-viewmodel

# 3. Develop your feature
# ... write code ...

# 4. Run full check (build + test)
./workflow.sh check

# 5. Take screenshots
./workflow.sh screenshot profile-screen.png

# 6. Create pull request
./workflow.sh create-pr FS-123
```

See [DEVELOPMENT_WORKFLOW.md](DEVELOPMENT_WORKFLOW.md) for detailed workflow documentation.

## Documentation

- **[DEVELOPMENT_WORKFLOW.md](DEVELOPMENT_WORKFLOW.md)** - Complete guide from ticket to PR
- **[AUTOMATION_GUIDE.md](AUTOMATION_GUIDE.md)** - Automation scripts usage
- **[FEATURE_BASED_STRUCTURE_GUIDE.md](FEATURE_BASED_STRUCTURE_GUIDE.md)** - Folder structure guidelines
- **[CLAUDE.md](CLAUDE.md)** - Project overview for Claude Code
- **[API_SETUP.md](API_SETUP.md)** - API configuration instructions

## Automation Tools

### Workflow Script (`workflow.sh`)

Automates common development tasks:

```bash
./workflow.sh create-branch FS-123 add-feature  # Create feature branch
./workflow.sh build                             # Build project
./workflow.sh test                              # Run tests
./workflow.sh run                               # Run in simulator
./workflow.sh screenshot feature.png            # Take screenshot
./workflow.sh check                             # Full check
./workflow.sh create-pr FS-123                  # Create PR
```

### Feature Generator (`create_feature.rb`)

Creates new features with MVVM structure:

```bash
ruby create_feature.rb Profile --with-viewmodel
ruby create_feature.rb Booking --with-model --with-viewmodel
```

### File Adder (`add_file_to_project.rb`)

Adds files to Xcode project:

```bash
ruby add_file_to_project.rb FlightSearch/Features/Profile/Views/ProfileView.swift
```

## Architecture

### MVVM Pattern

- **Models**: Data structures (Codable, Identifiable)
- **Views**: SwiftUI views (UI only, no business logic)
- **ViewModels**: Business logic, state management (ObservableObject)

### Repository Pattern

Data access is abstracted through repositories:
- `FlightRepository`: Flight search operations
- `StationRepository`: Airport data access

### Networking

Custom networking layer using:
- `ServiceHandler` package
- Protocol-based design
- Async/await support

## Dependencies

Managed via Swift Package Manager:

- **ServiceHandler** (1.0.1) - Networking layer
- **ActivityIndicatorView** (1.1.1) - Loading indicators
- **SwiftMacros** - Custom macros
- **CodingKeysGenerator** (0.1.4) - Codable support
- **swift-syntax** (509.1.1) - Swift syntax tools

## Building & Testing

### Build

```bash
# Using workflow script
./workflow.sh build

# Using xcodebuild
xcodebuild -project FlightSearch.xcodeproj \
  -scheme FlightSearch \
  -destination 'platform=iOS Simulator,name=iPhone 15' \
  build
```

### Test

```bash
# Using workflow script
./workflow.sh test

# Using xcodebuild
xcodebuild test -project FlightSearch.xcodeproj \
  -scheme FlightSearch \
  -destination 'platform=iOS Simulator,name=iPhone 15'
```

### Clean

```bash
./workflow.sh clean
```

## Contributing

1. Create a feature branch from `main`
2. Follow the MVVM architecture pattern
3. Write tests for new features
4. Update documentation as needed
5. Create a pull request with screenshots

See [DEVELOPMENT_WORKFLOW.md](DEVELOPMENT_WORKFLOW.md) for the complete contribution guide.

## Branching Strategy

- `main` - Production-ready code
- `feature/FS-XXX-description` - New features
- `bugfix/FS-XXX-description` - Bug fixes
- `hotfix/FS-XXX-description` - Urgent fixes
- `refactor/FS-XXX-description` - Code improvements

## Code Style

- Follow Swift API Design Guidelines
- Use meaningful variable names
- Keep functions small and focused
- Add documentation for public APIs
- Use MARK comments for organization

## License

Copyright © 2023 Gowtham Ravikumar. All rights reserved.

## Contact

- **Developer**: Gowtham Ravikumar
- **GitHub**: [@gowthamravi](https://github.com/gowthamravi)

---

**Built with ❤️ using SwiftUI and MVVM**