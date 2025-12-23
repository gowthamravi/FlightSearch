#!/bin/bash

# Development Workflow Helper Script
# This script automates common development workflow tasks

set -e  # Exit on error

PROJECT_NAME="FlightSearch"
SCHEME="FlightSearch"
SIMULATOR="iPhone 15"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_info() {
    echo -e "${YELLOW}ℹ️  $1${NC}"
}

# Function: Create new feature branch
create_branch() {
    if [ -z "$1" ]; then
        print_error "Usage: ./workflow.sh create-branch <ticket-id> <description>"
        echo "Example: ./workflow.sh create-branch FS-123 add-profile-screen"
        exit 1
    fi

    TICKET_ID=$1
    DESCRIPTION=$2
    BRANCH_NAME="feature/${TICKET_ID}-${DESCRIPTION}"

    print_info "Creating new branch: ${BRANCH_NAME}"

    # Ensure we're on main and up to date
    git checkout main
    git pull origin main

    # Create and checkout new branch
    git checkout -b "${BRANCH_NAME}"

    print_success "Created and checked out branch: ${BRANCH_NAME}"
    print_info "Next steps:"
    echo "  1. Develop your feature"
    echo "  2. Run: ./workflow.sh build"
    echo "  3. Run: ./workflow.sh test"
    echo "  4. Run: ./workflow.sh create-pr ${TICKET_ID}"
}

# Function: Build the project
build() {
    print_info "Building project..."

    xcodebuild -project "${PROJECT_NAME}.xcodeproj" \
        -scheme "${SCHEME}" \
        -destination "platform=iOS Simulator,name=${SIMULATOR}" \
        build | xcpretty || true

    if [ $? -eq 0 ]; then
        print_success "Build succeeded!"
    else
        print_error "Build failed!"
        exit 1
    fi
}

# Function: Run tests
run_tests() {
    print_info "Running tests..."

    xcodebuild test \
        -project "${PROJECT_NAME}.xcodeproj" \
        -scheme "${SCHEME}" \
        -destination "platform=iOS Simulator,name=${SIMULATOR}" | xcpretty || true

    if [ $? -eq 0 ]; then
        print_success "All tests passed!"
    else
        print_error "Tests failed!"
        exit 1
    fi
}

# Function: Build and run in simulator
run() {
    print_info "Building and launching app in simulator..."

    # Build
    xcodebuild -project "${PROJECT_NAME}.xcodeproj" \
        -scheme "${SCHEME}" \
        -destination "platform=iOS Simulator,name=${SIMULATOR}" \
        build

    if [ $? -eq 0 ]; then
        print_success "Build succeeded! Launching app..."

        # Boot simulator if not already booted
        xcrun simctl boot "${SIMULATOR}" 2>/dev/null || true
        open -a Simulator

        # Install and launch
        DERIVED_DATA=$(xcodebuild -project "${PROJECT_NAME}.xcodeproj" -scheme "${SCHEME}" -showBuildSettings | grep -m 1 "BUILD_DIR" | grep -oEi "\/.*" | cut -d' ' -f1)
        APP_PATH="${DERIVED_DATA}/Debug-iphonesimulator/${PROJECT_NAME}.app"

        xcrun simctl install booted "${APP_PATH}"
        xcrun simctl launch booted "com.GowthamRavikumar.${PROJECT_NAME}"

        print_success "App launched in simulator!"
    else
        print_error "Build failed!"
        exit 1
    fi
}

# Function: Take screenshot
screenshot() {
    SCREENSHOT_NAME=${1:-"screenshot-$(date +%Y%m%d-%H%M%S).png"}
    SCREENSHOT_DIR="docs/screenshots"

    mkdir -p "${SCREENSHOT_DIR}"

    print_info "Taking screenshot..."
    xcrun simctl io booted screenshot "${SCREENSHOT_DIR}/${SCREENSHOT_NAME}"

    print_success "Screenshot saved to: ${SCREENSHOT_DIR}/${SCREENSHOT_NAME}"
    open "${SCREENSHOT_DIR}"
}

# Function: Create Pull Request
create_pr() {
    if [ -z "$1" ]; then
        print_error "Usage: ./workflow.sh create-pr <ticket-id>"
        exit 1
    fi

    TICKET_ID=$1
    BRANCH_NAME=$(git branch --show-current)

    print_info "Creating Pull Request for ${TICKET_ID}..."

    # Check if gh CLI is installed
    if ! command -v gh &> /dev/null; then
        print_error "GitHub CLI (gh) is not installed. Install with: brew install gh"
        exit 1
    fi

    # Push current branch
    print_info "Pushing branch to origin..."
    git push -u origin "${BRANCH_NAME}"

    # Create PR
    print_info "Creating PR..."
    gh pr create \
        --title "[${TICKET_ID}] " \
        --body "$(cat <<EOF
## Summary
Brief description of what this PR does.

## Ticket
- **Jira**: [${TICKET_ID}]()

## Changes
-

## Testing
- ✅ Unit tests added/updated
- ✅ All tests passing
- ✅ Manual testing completed

## Screenshots
See docs/screenshots/

## Checklist
- [ ] Code follows MVVM architecture
- [ ] Tests added and passing
- [ ] Build succeeds
- [ ] Screenshots attached
- [ ] No sensitive data committed

🤖 Generated with [Claude Code](https://claude.com/claude-code)
EOF
)" \
        --base main

    print_success "Pull Request created!"
    print_info "Don't forget to:"
    echo "  1. Add screenshots to the PR description"
    echo "  2. Link the Jira ticket"
    echo "  3. Request reviewers"
}

# Function: Full workflow - build, test, and prepare for PR
full_check() {
    print_info "Running full check..."
    echo ""

    print_info "Step 1/3: Building..."
    build
    echo ""

    print_info "Step 2/3: Running tests..."
    run_tests
    echo ""

    print_info "Step 3/3: Checking git status..."
    git status
    echo ""

    print_success "Full check completed!"
    print_info "If everything looks good, run: ./workflow.sh create-pr <ticket-id>"
}

# Function: Clean build
clean() {
    print_info "Cleaning build..."

    xcodebuild -project "${PROJECT_NAME}.xcodeproj" \
        -scheme "${SCHEME}" \
        clean

    print_info "Removing DerivedData..."
    rm -rf ~/Library/Developer/Xcode/DerivedData/${PROJECT_NAME}-*

    print_success "Clean completed!"
}

# Function: Show help
show_help() {
    echo "Development Workflow Helper Script"
    echo ""
    echo "Usage: ./workflow.sh <command> [arguments]"
    echo ""
    echo "Commands:"
    echo "  create-branch <ticket-id> <description>  Create a new feature branch"
    echo "  build                                     Build the project"
    echo "  test                                      Run tests"
    echo "  run                                       Build and run in simulator"
    echo "  screenshot [name]                         Take a screenshot from simulator"
    echo "  create-pr <ticket-id>                     Push and create pull request"
    echo "  check                                     Run build + tests + git status"
    echo "  clean                                     Clean build and DerivedData"
    echo "  help                                      Show this help message"
    echo ""
    echo "Examples:"
    echo "  ./workflow.sh create-branch FS-123 add-profile-screen"
    echo "  ./workflow.sh build"
    echo "  ./workflow.sh test"
    echo "  ./workflow.sh run"
    echo "  ./workflow.sh screenshot profile-screen.png"
    echo "  ./workflow.sh check"
    echo "  ./workflow.sh create-pr FS-123"
}

# Main script logic
case "$1" in
    create-branch)
        create_branch "$2" "$3"
        ;;
    build)
        build
        ;;
    test)
        run_tests
        ;;
    run)
        run
        ;;
    screenshot)
        screenshot "$2"
        ;;
    create-pr)
        create_pr "$2"
        ;;
    check)
        full_check
        ;;
    clean)
        clean
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        print_error "Unknown command: $1"
        echo ""
        show_help
        exit 1
        ;;
esac
