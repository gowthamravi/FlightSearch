# Development Workflow Guide

This guide outlines the standard development workflow for the FlightSearch project, from receiving a ticket to creating a pull request.

## Workflow Overview

```
New Ticket → Create Branch → Develop → Test → Build → Screenshot → PR → Review → Merge
```

## Step-by-Step Process

### 1. Create New Branch from Main

When a new ticket arrives, always create a feature branch from `main`:

```bash
# Ensure you're on main and it's up to date
git checkout main
git pull origin main

# Create a new branch following the naming convention
# Format: feature/<ticket-id>-<brief-description>
# Example: feature/FS-123-add-profile-screen
git checkout -b feature/<ticket-id>-<brief-description>
```

**Branch Naming Conventions:**
- **Feature**: `feature/FS-XXX-description` (new functionality)
- **Bug Fix**: `bugfix/FS-XXX-description` (bug fixes)
- **Hotfix**: `hotfix/FS-XXX-description` (urgent production fixes)
- **Refactor**: `refactor/FS-XXX-description` (code improvements)

### 2. Work on the Branch

Follow the MVVM architecture and folder structure:

```bash
# Create new feature using automation script
ruby create_feature.rb <FeatureName> --with-viewmodel

# Or manually create files in the proper structure
# Features/<FeatureName>/Models/
# Features/<FeatureName>/Views/
# Features/<FeatureName>/ViewModels/
```

**Development Guidelines:**
- Follow MVVM architecture pattern
- Keep Views simple (UI only)
- Put business logic in ViewModels
- Use Repositories for data access
- Add proper code documentation
- Follow Swift naming conventions

### 3. Add Test Cases

Create corresponding test files for your implementation:

```bash
# Test file location
# FlightSearchTests/<FeatureName>Tests/
#   ├── <FeatureName>ViewModelTests.swift
#   ├── <FeatureName>RepositoryTests.swift
#   └── <FeatureName>IntegrationTests.swift
```

**Test Coverage Requirements:**
- Unit tests for ViewModels
- Unit tests for Repositories
- Integration tests for critical flows
- UI tests for main user journeys (optional)

**Example Test Structure:**
```swift
import XCTest
@testable import FlightSearch

final class ProfileViewModelTests: XCTestCase {
    var sut: ProfileViewModel!

    override func setUp() {
        super.setUp()
        sut = ProfileViewModel()
    }

    override func tearDown() {
        sut = nil
        super.tearDown()
    }

    func testExample() {
        // Given

        // When

        // Then
        XCTAssertTrue(true)
    }
}
```

### 4. Build the Project

Before creating a PR, ensure the project builds successfully:

```bash
# Clean build
xcodebuild -project FlightSearch.xcodeproj -scheme FlightSearch clean

# Build for simulator
xcodebuild -project FlightSearch.xcodeproj \
  -scheme FlightSearch \
  -destination 'platform=iOS Simulator,name=iPhone 15' \
  build

# Run tests
xcodebuild test -project FlightSearch.xcodeproj \
  -scheme FlightSearch \
  -destination 'platform=iOS Simulator,name=iPhone 15'
```

**Build Checklist:**
- ✅ No compilation errors
- ✅ No warnings (or documented exceptions)
- ✅ All tests passing
- ✅ Code follows project style guidelines

### 5. Take Screenshots

Capture screenshots of your implementation for documentation:

**Using Simulator:**
1. Run the app in iOS Simulator
2. Navigate to your new feature
3. Capture screenshots: `Cmd + S` or `File > Save Screen`
4. Screenshots saved to: `~/Desktop`

**Using Command Line:**
```bash
# Launch app in simulator
xcodebuild -project FlightSearch.xcodeproj \
  -scheme FlightSearch \
  -destination 'platform=iOS Simulator,name=iPhone 15' \
  build

# Take screenshot
xcrun simctl io booted screenshot ~/Desktop/feature-screenshot.png
```

**Screenshot Guidelines:**
- Capture key screens showing the new functionality
- Include different states (empty, loading, error, success)
- Show user interactions and flows
- Use device frames for better presentation (optional)

**Organize Screenshots:**
```bash
# Create a screenshots folder in your branch
mkdir -p docs/screenshots/<ticket-id>
mv ~/Desktop/feature-screenshot.png docs/screenshots/<ticket-id>/
```

### 6. Commit Your Changes

Follow the commit message format:

```bash
# Stage your changes
git add .

# Check what's being committed
git status
git diff --cached

# Commit with descriptive message
git commit -m "$(cat <<'EOF'
[FS-XXX] Brief description of changes

Detailed description:
- What was implemented
- Why it was implemented this way
- Any important technical decisions

Testing:
- Added unit tests for ViewModel
- Added integration tests for repository
- All tests passing

Screenshots:
- See docs/screenshots/FS-XXX/

🤖 Generated with [Claude Code](https://claude.com/claude-code)

Co-Authored-By: Claude Opus 4.5 <noreply@anthropic.com>
EOF
)"
```

**Commit Message Format:**
```
[TICKET-ID] Short summary (50 chars or less)

Detailed description of changes:
- Bullet point 1
- Bullet point 2

Testing:
- Test coverage details

Related to: JIRA-TICKET-ID
```

### 7. Push Branch and Create Pull Request

```bash
# Push your feature branch
git push -u origin feature/<ticket-id>-<brief-description>

# Create PR using GitHub CLI
gh pr create \
  --title "[FS-XXX] Feature Title" \
  --body "$(cat <<'EOF'
## Summary
Brief description of what this PR does.

## Ticket
- **Jira**: [FS-XXX](link-to-jira-ticket)

## Changes
- Change 1
- Change 2
- Change 3

## Technical Details
### Architecture
- Follows MVVM pattern
- Uses Repository pattern for data access

### Implementation
- Created `<FeatureName>ViewModel` for business logic
- Added `<FeatureName>View` for UI
- Integrated with existing navigation flow

## Testing
### Test Coverage
- ✅ Unit tests for ViewModel
- ✅ Repository tests
- ✅ Integration tests
- ✅ Manual testing on iPhone 15 simulator

### Test Results
All tests passing:
- Unit Tests: XX/XX passed
- Integration Tests: XX/XX passed

## Screenshots
### Before
(If applicable)

### After
![Feature Screenshot 1](docs/screenshots/FS-XXX/screenshot-1.png)
![Feature Screenshot 2](docs/screenshots/FS-XXX/screenshot-2.png)

## Checklist
- [x] Code follows project MVVM architecture
- [x] Added appropriate test coverage
- [x] All tests passing
- [x] Build succeeds with no warnings
- [x] Screenshots attached
- [x] Documentation updated (if needed)
- [x] No sensitive data (API keys, tokens) committed

## Notes
Any additional context or notes for reviewers.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
EOF
)" \
  --base main
```

**Attach Screenshots to PR:**

If using GitHub web interface:
1. Go to your PR page
2. Edit the description
3. Drag and drop screenshots into the description
4. GitHub will upload and embed them automatically

### 8. PR Review Process

**After creating the PR:**
1. Assign reviewers
2. Link to Jira ticket
3. Wait for CI/CD checks to pass
4. Address review comments
5. Make requested changes in the same branch
6. Push updates (PR will update automatically)

**Responding to Review Comments:**
```bash
# Make changes based on feedback
# ... edit files ...

# Commit with reference to review
git add .
git commit -m "[FS-XXX] Address PR review comments

- Fixed issue X as suggested
- Refactored Y for better readability
- Added test case for edge case Z
"

# Push updates
git push
```

### 9. Merge and Cleanup

After PR approval:

```bash
# Merge via GitHub interface (preferred)
# Or using gh CLI:
gh pr merge <pr-number> --squash --delete-branch

# Switch back to main and update
git checkout main
git pull origin main

# Delete local feature branch
git branch -d feature/<ticket-id>-<brief-description>
```

## Quick Reference Commands

### Using Workflow Helper Script (Recommended)

The `workflow.sh` script automates common tasks:

```bash
# Create new feature branch
./workflow.sh create-branch FS-123 add-profile-screen

# Build the project
./workflow.sh build

# Run tests
./workflow.sh test

# Build and run in simulator
./workflow.sh run

# Take screenshot
./workflow.sh screenshot profile-screen.png

# Run full check (build + test + status)
./workflow.sh check

# Create pull request
./workflow.sh create-pr FS-123

# Clean build
./workflow.sh clean
```

### Manual Commands (Alternative)

### Start New Feature
```bash
git checkout main && git pull origin main
git checkout -b feature/FS-XXX-description
ruby create_feature.rb FeatureName --with-viewmodel
```

### Build and Test
```bash
xcodebuild -project FlightSearch.xcodeproj -scheme FlightSearch build
xcodebuild test -project FlightSearch.xcodeproj -scheme FlightSearch
```

### Create PR
```bash
git add .
git commit -m "[FS-XXX] Feature description"
git push -u origin feature/FS-XXX-description
gh pr create --title "[FS-XXX] Title" --body "Description"
```

## Tools and Resources

### Required Tools
- **Xcode**: Latest stable version
- **GitHub CLI**: `brew install gh`
- **Ruby**: For automation scripts
- **xcodeproj gem**: `gem install xcodeproj`

### Helpful Commands
```bash
# Check current branch
git branch --show-current

# View commit history
git log --oneline -10

# View file changes
git diff

# Undo last commit (keep changes)
git reset --soft HEAD~1

# Stash changes temporarily
git stash
git stash pop
```

## Best Practices

### Code Quality
- Write self-documenting code
- Add comments for complex logic
- Follow Swift API Design Guidelines
- Use meaningful variable and function names
- Keep functions small and focused

### Testing
- Write tests before or alongside implementation (TDD)
- Test edge cases and error conditions
- Mock dependencies in unit tests
- Keep tests fast and independent

### Documentation
- Update README if adding new features
- Add inline documentation for public APIs
- Keep AUTOMATION_GUIDE.md updated
- Document architectural decisions

### Git Hygiene
- Make small, focused commits
- Write descriptive commit messages
- Don't commit commented-out code
- Keep branches short-lived
- Rebase if needed to keep history clean

## Troubleshooting

### Build Failures
```bash
# Clean derived data
rm -rf ~/Library/Developer/Xcode/DerivedData

# Clean build folder
xcodebuild clean

# Reset package cache
rm -rf ~/Library/Caches/org.swift.swiftpm
```

### Merge Conflicts
```bash
# Update your branch with latest main
git checkout main
git pull origin main
git checkout feature/FS-XXX-description
git rebase main

# Resolve conflicts in Xcode or editor
# After resolving:
git add .
git rebase --continue
```

### Failed Tests
- Run tests in Xcode for better debugging
- Check test logs for failure details
- Verify test data and mocks are correct
- Ensure tests are independent

## Related Documentation

- [AUTOMATION_GUIDE.md](AUTOMATION_GUIDE.md) - Automation scripts usage
- [FEATURE_BASED_STRUCTURE_GUIDE.md](FEATURE_BASED_STRUCTURE_GUIDE.md) - Folder structure
- [CLAUDE.md](CLAUDE.md) - Project overview and setup
- [API_SETUP.md](API_SETUP.md) - API configuration

---

**Remember**: Quality over speed. Take time to write good tests, clean code, and thorough documentation.
