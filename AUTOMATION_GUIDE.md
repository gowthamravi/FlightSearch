# Automation Scripts Guide

This project includes Ruby automation scripts to help maintain the feature-based MVVM structure.

## Prerequisites

Install the xcodeproj gem:
```bash
gem install xcodeproj
```

## Available Scripts

### 1. Create New Feature (`create_feature.rb`)

Creates a new feature following the MVVM architecture pattern.

**Usage:**
```bash
ruby create_feature.rb <FeatureName> [options]
```

**Options:**
- `--with-model`: Creates a Models folder with a model file
- `--with-viewmodel`: Creates a ViewModels folder with a ViewModel file

**Examples:**

Create a simple feature with just a view:
```bash
ruby create_feature.rb Profile
```

Create a feature with ViewModel:
```bash
ruby create_feature.rb Profile --with-viewmodel
```

Create a complete feature with Model and ViewModel:
```bash
ruby create_feature.rb Booking --with-model --with-viewmodel
```

**What it creates:**
```
Features/
  └── <FeatureName>/
      ├── Models/             (if --with-model)
      │   └── <FeatureName>.swift
      ├── Views/
      │   └── <FeatureName>View.swift
      └── ViewModels/         (if --with-viewmodel)
          └── <FeatureName>ViewModel.swift
```

### 2. Add File to Project (`add_file_to_project.rb`)

Adds an existing Swift file to the Xcode project build phase.

**Usage:**
```bash
ruby add_file_to_project.rb <file_path> [group_path]
```

**Examples:**

Add a file (group path inferred from file location):
```bash
ruby add_file_to_project.rb FlightSearch/Features/Profile/Views/ProfileView.swift
```

Add a file to a specific group:
```bash
ruby add_file_to_project.rb FlightSearch/Core/Utils/Helper.swift FlightSearch/Core/Utils
```

## Project Structure

The automation scripts maintain this folder structure:

```
FlightSearch/
├── App/
│   └── FlightSearchApp.swift
│
├── Features/
│   ├── FlightSearch/
│   │   ├── Views/
│   │   │   └── FlightSearchView.swift
│   │   └── ViewModels/
│   │       └── FlightSearchViewModel.swift
│   │
│   ├── Stations/
│   │   ├── Models/
│   │   │   └── Station.swift
│   │   ├── Views/
│   │   │   └── StationListView.swift
│   │   └── ViewModels/
│   │       └── StationSelectionViewModel.swift
│   │
│   ├── Passenger/
│   │   └── Views/
│   │       ├── Passenger.swift
│   │       └── Passengers.swift
│   │
│   └── Flights/
│       └── Views/
│           ├── FlightsListView.swift
│           ├── FlightRow.swift
│           ├── FareView.swift
│           └── NoFlightView.swift
│
├── Data/
│   ├── Repositories/
│   │   ├── FlightRepository.swift
│   │   ├── FlightRepositoryProtocol.swift
│   │   ├── StationRepository.swift
│   │   └── StationRepositoryProtocol.swift
│   └── Services/
│       └── FlightSearchingService.swift
│
├── Core/
│   ├── Extensions/
│   ├── Networking/
│   └── UI/
│
└── Resources/
    ├── Assets.xcassets
    └── airport.json
```

## Best Practices

1. **Always use the automation scripts** when creating new features to maintain consistency
2. **Follow the naming convention**: FeatureName should be PascalCase (e.g., "UserProfile", "FlightBooking")
3. **Use ViewModels** for any feature that has business logic or state management
4. **Use Models** for features that work with data structures
5. **Keep Views simple** - they should only handle UI, delegating logic to ViewModels

## Troubleshooting

**Issue**: "cannot load such file -- xcodeproj"
**Solution**: Install the gem with `gem install xcodeproj`

**Issue**: Script fails with permission error
**Solution**: Make the script executable with `chmod +x create_feature.rb`

**Issue**: File already exists error
**Solution**: Remove the existing feature folder or choose a different name

## Future Enhancements

Consider adding these automation scripts in the future:
- `create_repository.rb` - Creates a new repository with protocol
- `create_service.rb` - Creates a new service class
- `create_extension.rb` - Creates a new extension file in Core/Extensions
- `cleanup_project.rb` - Removes orphaned file references
