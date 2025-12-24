# AI Agent Workflow: Flightly MVVM Task Implementation

## Phase 1: Discovery & Planning

### Step 1: Ticket Analysis and MVVM Context Discovery

1. **Analyze Ticket Requirements**:
* Extract core requirements from the JIRA ticket ID provided in the `/start-ticket` command.
* Identify if the task requires a new **View**, modifications to an existing **ViewModel**, or updates to the **Model/Service** layer.


2. **Map the MVVM Chain**:
* **View**: Identify the SwiftUI Views or UIKit ViewControllers that need to observe changes.
* **ViewModel**: Search for the corresponding ViewModel. Identify the `@Published` properties (SwiftUI) or Combine/Observable patterns currently in use.
* **Model/Service**: Locate the Data Models and API/Repository Services that provide data to the ViewModel.


3. **Codebase Exploration**:
* Search for existing Repository or Service patterns to ensure the new implementation follows the project's dependency injection style.
* Check for existing Protocols used for mocking Services in unit tests.
* Ensure the proposed changes adhere to **iOS 16.0+** standards (e.g., using `NavigationStack` instead of `NavigationView`).


4. **Initial Findings & Alignment**:
* Summarize the impact: *"I will be adding/modifying the [Name]ViewModel to handle [X] and updating [Name]View to reflect these changes."*
* **Ask**: *"I've mapped out the MVVM components for ticket (((ticket_id))). I plan to interface with the [ExistingService] to fetch the required data. Does this architectural approach match your project's implementation of MVVM?"*
* Look for existing code patterns in these modules when planning the implementation.



### Step 2: Fetch Figma Designs and Assets

If the ticket includes a Figma link:

1. **Fetch Figma Design Structure**:
   * Use Figma API to get the node structure
   * Identify all UI components and their hierarchy
   * List all image/icon assets that need to be exported

2. **Download Assets (Always PNG)**:
   * **ALWAYS use PNG format** - never PDF or SVG
   * Download at **all 3 scales** (@1x, @2x, @3x) directly from Figma API
   * Use `format=png&scale=1`, `scale=2`, `scale=3` parameters
   * **Do NOT ask permission** - proceed automatically

3. **Create Asset Imagesets**:
   * Create `.imageset` folders in `Assets.xcassets`
   * Add all 3 PNG files per asset
   * Generate proper `Contents.json` for each imageset

4. **Asset Naming Convention**:
   * Icons: `{IconName}.imageset/` with `{IconName}.png`, `{IconName}@2x.png`, `{IconName}@3x.png`
   * Images: Same pattern

Example Figma API calls:
```bash
# Get image URLs at each scale
curl -H "X-Figma-Token: $TOKEN" \
  "https://api.figma.com/v1/images/{FILE_ID}?ids={NODE_IDS}&format=png&scale=1"
curl -H "X-Figma-Token: $TOKEN" \
  "https://api.figma.com/v1/images/{FILE_ID}?ids={NODE_IDS}&format=png&scale=2"
curl -H "X-Figma-Token: $TOKEN" \
  "https://api.figma.com/v1/images/{FILE_ID}?ids={NODE_IDS}&format=png&scale=3"
```

### Step 3: Create Implementation Plan

1. Based on the ticket analysis and any Figma details provided, create a detailed implementation plan using the **Todowrite** tool.
2. Break down the task into specific, actionable steps including:
* Files that need to be created or modified.
* Code changes required.
* Unit tests to be written.
* Any potential challenges or considerations.


3. Present the plan to the user and ask: *"I've created an implementation plan above. Does this approach look good to you, or would you like to adjust anything?"*
4. **Wait** for user approval before proceeding.

---

## Phase 2: Execution

### Step 4: Implementation

1. Once the plan is approved, walk through each todo item systematically.
2. **Write Code following project guidelines**:
* Use **Swift 5.10** (Swift 6.0 friendly where possible).
* Support **iOS 16.0+** baseline.
* Follow **SOLID** principles.
* Never force-unwrap optionals.
* Follow existing code style and conventions.
* **DO NOT add any commentary comments in the code**—write clean, self-documenting code.


3. **IMPORTANT - New Swift File Creation**:
* When creating any new Swift files, you **MUST** add them to the Xcode project so they appear in the Xcode IDE.
* **For Tuist projects**: Add the file to the appropriate `Project.swift` target definition.
* **For standard Xcode projects**: Use `xcodebuild` or `.pbxproj` manipulation.
* Verify the file is properly referenced and visible in Xcode.


4. **Write Comprehensive Unit Tests**:
* Analyze existing test patterns in the codebase.
* Aim for a minimum of **80% coverage**.
* Use appropriate mocks and test doubles.
* Any new test files must also be added to the Xcode project.
* **DO NOT add commentary comments in test code.**


5. Mark each todo as completed as you finish it.

### Step 5: Verify Build and Tests

1. Build the project.
2. Run the unit tests.
3. Fix any compilation errors or test failures.
4. Only mark implementation as complete when the build succeeds and all tests pass.

---

## Phase 3: Completion & PR Generation

### Step 6: Summary and Next Steps

1. Provide a summary of what was implemented.
2. List all files created or modified.
3. **Ask the user**: *"Implementation complete! Please perform your manual testing. Once you've finished testing, would you like me to automatically run the task-completed workflow to generate a PR description?"*
4. If the user confirms testing is complete:
* Execute the **task-completed** workflow automatically.
* **Fill in the PR sections**:
* Use the JIRA ticket ID.
* Summarize the implementation.
* List key technical details and files changed.
* For UI changes, ask the user to provide screenshots.
* Provide clear testing instructions.


### Step 7: Present and Get Next Action

1. Show the generated PR description to the user.
2. **Ask**: *"Here's the PR description I've generated. Would you like me to make any changes, or should I proceed to create the pull request now?"*
3. If user confirms: Execute the **create-pr** workflow immediately.

---

## Important Notes:

* Use the **Todowrite** tool throughout to track progress.
* Keep the user informed at each major step.
* **Never add commentary comments**—code should be self-documenting.
* **Always ensure new Swift files are properly added to the Xcode project.**
* Remember the ticket ID `(((ticket_id)))` for all references.
