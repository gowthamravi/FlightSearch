# Folder Reorganization Guide

## Goal Structure (Option 1: Group by Feature)
```
FlightSearch/
├── Data/
│   └── Repositories/
│       ├── FlightRepository.swift
│       ├── FlightRepositoryProtocol.swift
│       ├── StationRepository.swift
│       └── StationRepositoryProtocol.swift
├── FlightSearchView/
│   ├── FlightSearchView.swift
│   ├── FlightSearchViewModel.swift
│   ├── PassengerSelectionViewModel.swift
│   └── StationView/
│       ├── StationListView.swift
│       └── StationSelectionViewModel.swift
```

## Step-by-Step Instructions

### 1. Open Project
- Project is already open in Xcode (or open `FlightSearch.xcodeproj`)
- Look at the **Project Navigator** on the left side

### 2. Create Data Folder
- Right-click on the **FlightSearch** folder (yellow folder, not the blue project icon)
- Select **New Group**
- Name it: `Data`

### 3. Move Repositories into Data
- **Drag** the entire `Repositories` folder
- **Drop** it onto the `Data` folder you just created
- The folder should now be nested: `Data/Repositories`

### 4. Move ViewModels to Features
**Move FlightSearchViewModel:**
- Find `ViewModels/FlightSearchViewModel.swift`
- **Drag** it to the `FlightSearchView` folder
- Drop it there

**Move PassengerSelectionViewModel:**
- Find `ViewModels/PassengerSelectionViewModel.swift`
- **Drag** it to the `FlightSearchView` folder
- Drop it there

**Move StationSelectionViewModel:**
- Find `ViewModels/StationSelectionViewModel.swift`
- **Drag** it to `FlightSearchView/StationView` folder
- Drop it there

### 5. Delete Empty ViewModels Folder
- The `ViewModels` folder should now be empty
- Right-click on `ViewModels` folder
- Select **Delete** → **Move to Trash**

### 6. Save and Build
- Press **Cmd+S** to save
- Press **Cmd+B** to build
- Should see "Build Succeeded"

### 7. Verify Structure
Your Project Navigator should now show:
```
▼ FlightSearch
  ▼ Data
    ▼ Repositories
      • FlightRepository.swift
      • FlightRepositoryProtocol.swift
      • StationRepository.swift
      • StationRepositoryProtocol.swift
  ▼ FlightSearchView
    • FlightSearchView.swift
    • FlightSearchViewModel.swift
    • PassengerSelectionViewModel.swift
    ▼ StationView
      • StationListView.swift
      • StationSelectionViewModel.swift
```

## After You're Done

Let me know and I'll:
1. Check the git status
2. Commit the reorganized structure
3. Push to GitHub

---

**Note:** Xcode will automatically update all the project references when you drag and drop in the Project Navigator. No manual edits needed!
