# Feature-Based MVVM Structure (Medium Article Pattern)

## Recommended Structure for FlightSearch

Based on the Medium article by Rogerio Pires, here's the optimal structure:

```
FlightSearch/
├── App/
│   └── FlightSearchApp.swift
│
├── Features/
│   ├── FlightSearch/
│   │   ├── Models/
│   │   │   └── PassengerCount.swift
│   │   ├── Views/
│   │   │   ├── FlightSearchView.swift
│   │   │   ├── SearchCardView.swift
│   │   │   ├── HeaderView.swift
│   │   │   ├── TripTypeSelector.swift
│   │   │   └── OfferZoneView.swift
│   │   └── ViewModels/
│   │       ├── FlightSearchViewModel.swift
│   │       └── PassengerSelectionViewModel.swift
│   │
│   ├── Stations/
│   │   ├── Models/
│   │   │   ├── Station.swift
│   │   │   └── StationType.swift
│   │   ├── Views/
│   │   │   ├── StationListView.swift
│   │   │   └── StationRowItem.swift
│   │   └── ViewModels/
│   │       └── StationSelectionViewModel.swift
│   │
│   ├── Flights/
│   │   ├── Models/
│   │   │   ├── Flights.swift
│   │   │   ├── FlightSearchResponse.swift
│   │   │   ├── Bounds.swift
│   │   │   └── Segments.swift
│   │   ├── Views/
│   │   │   ├── FlightsListView.swift
│   │   │   ├── FlightRow.swift
│   │   │   ├── FareView.swift
│   │   │   └── NoFlightView.swift
│   │   └── ViewModels/
│   │
│   └── Guest/
│       ├── Views/
│       │   ├── GuestView.swift
│       │   ├── MainView.swift
│       │   └── FavouriteView.swift
│       └── ViewModels/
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
│   │   ├── Date+Extension.swift
│   │   ├── String+Extension.swift
│   │   ├── URL+Extension.swift
│   │   ├── Button+Extension.swift
│   │   ├── NavigationPath.swift
│   │   └── StepperView+Extension.swift
│   ├── Networking/
│   │   ├── BaseURL.swift
│   │   └── Requests.swift
│   └── UI/
│       ├── ActivityIndicator.swift
│       ├── BorderedView+ViewModifier.swift
│       └── ContentUnAvailableCustomView.swift
│
└── Resources/
    ├── Assets.xcassets
    ├── airport.json
    └── Preview Content/
```

## Step-by-Step in Xcode

### 1. Create Main Structure
Right-click on **FlightSearch** folder → New Group for each:
- `App`
- `Features`
- `Data`
- `Core`
- `Resources`

### 2. Create Feature Folders
Inside `Features`, create groups:
- `FlightSearch` (create Models, Views, ViewModels subgroups)
- `Stations` (create Models, Views, ViewModels subgroups)
- `Flights` (create Models, Views, ViewModels subgroups)
- `Guest` (create Views, ViewModels subgroups)

### 3. Create Data Structure
Inside `Data`, create:
- `Repositories` folder (move existing repository files here)
- `Services` folder

### 4. Create Core Structure
Inside `Core`, create:
- `Extensions` folder
- `Networking` folder
- `UI` folder

### 5. Move Files

**FlightSearch Feature:**
- Move `FlightSearchView.swift` → `Features/FlightSearch/Views/`
- Move `FlightSearchViewModel.swift` → `Features/FlightSearch/ViewModels/`
- Move `PassengerSelectionViewModel.swift` → `Features/FlightSearch/ViewModels/`

**Stations Feature:**
- Move `Station.swift` → `Features/Stations/Models/`
- Move `StationListView.swift` → `Features/Stations/Views/`
- Move `StationSelectionViewModel.swift` → `Features/Stations/ViewModels/`

**Flights Feature:**
- Move all flight-related views → `Features/Flights/Views/`
- Move flight models → `Features/Flights/Models/`

**Data Layer:**
- Move `Repositories/` → `Data/Repositories/`
- Move `FlightSearchingService.swift` → `Data/Services/`

**Core:**
- Move all extensions → `Core/Extensions/`
- Move `BaseURL.swift`, `Requests.swift` → `Core/Networking/`
- Move UI components → `Core/UI/`

**Resources:**
- Move `Assets.xcassets` → `Resources/`
- Move `airport.json` → `Resources/`

### 6. App Entry
- Move `FlightSearchApp.swift` → `App/`

## Benefits of This Structure

✅ **Clear separation** by feature (not by layer)
✅ **Scalable** - easy to add new features
✅ **Team-friendly** - developers can work on different features
✅ **Testable** - each feature is self-contained
✅ **Modular** - features can become modules later

## After Reorganization

Build the project (Cmd+B) to ensure everything still works!

---

**Source:** [Implementing MVVM in SwiftUI with Organized Folder Structures](https://medium.com/@rogeriocpires_128/implementing-mvvm-in-swiftui-with-organized-folder-structures-bc86845eead8)
