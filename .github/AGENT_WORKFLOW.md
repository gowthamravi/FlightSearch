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

**IMPORTANT: Do NOT ask permission for any Figma operations. Proceed automatically.**

1. **Download Full Screen Image First**:
   * Export the entire screen/frame as PNG at 2x scale
   * Save to `/tmp/figma_design.png` for reference
   * **This is your source of truth** - always compare against this image

2. **Analyze Figma Design Structure**:
   * Use Figma API to get the node structure with dimensions
   * Extract **exact dimensions** (width x height) for every component
   * Extract **exact colors** (hex values) for fills, strokes, text
   * Extract **exact positions** (x, y coordinates) to understand layout
   * Identify which elements are icons vs images vs vectors

3. **Identify Correct Asset Node IDs**:
   * Icons may be nested inside frames - find the correct exportable node
   * If a node returns `null` when exporting, try the parent GROUP or FRAME
   * Verify icon appearance by comparing with the full screen image

4. **Download Assets (Always PNG)**:
   * **ALWAYS use PNG format** - never PDF or SVG
   * Download at **all 3 scales** (@1x, @2x, @3x) directly from Figma API
   * Use `format=png&scale=1`, `scale=2`, `scale=3` parameters
   * **Do NOT ask permission** - proceed automatically
   * **Do NOT convert between formats** - download PNG directly

5. **Create Asset Imagesets**:
   * Create `.imageset` folders in `Assets.xcassets`
   * Add all 3 PNG files per asset
   * Generate proper `Contents.json` for each imageset

6. **Asset Naming Convention**:
   * Icons: `{IconName}.imageset/` with `{IconName}.png`, `{IconName}@2x.png`, `{IconName}@3x.png`
   * Images: Same pattern

Example Figma API calls:
```bash
# Download full screen for reference
curl -H "X-Figma-Token: $TOKEN" \
  "https://api.figma.com/v1/images/{FILE_ID}?ids={SCREEN_NODE_ID}&format=png&scale=2"

# Get node structure with dimensions
curl -H "X-Figma-Token: $TOKEN" \
  "https://api.figma.com/v1/files/{FILE_ID}/nodes?ids={NODE_ID}"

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

### Step 6: Verify UI Against Figma (CRITICAL)

**Do NOT skip this step. Verify EVERY component against Figma.**

1. **Component-by-Component Verification**:
   * Open the Figma design image (`/tmp/figma_design.png`)
   * Compare EACH UI component against the Figma design
   * Check the following for every element:

   | Check | What to Verify |
   |-------|---------------|
   | **Position** | Is the element in the correct location? (left/right/center) |
   | **Size** | Does it match Figma dimensions? (width x height in pixels) |
   | **Colors** | Are fill colors, stroke colors, text colors correct? (hex values) |
   | **Icons** | Is the correct icon being used? Does it look like Figma? |
   | **Spacing** | Are margins and paddings correct? |
   | **Layout** | Is the layout structure correct? (HStack vs VStack vs ZStack) |
   | **Typography** | Font size, weight, color matching? |

2. **Common Mistakes to Avoid**:
   * Using system icons (SF Symbols) instead of Figma assets
   * Adding backgrounds/circles to icons when Figma shows none
   * Wrong layout container (HStack instead of ZStack for overlays)
   * Hardcoded colors that don't match Figma hex values
   * Elements in wrong positions (left vs right)
   * Missing or extra UI elements

3. **Create Verification Checklist**:
   ```
   [ ] Header - positions, icons, sizes correct
   [ ] Form fields - widths, borders, colors correct
   [ ] Buttons - sizes, colors, icons (or no icons) correct
   [ ] Icons - correct assets, no unwanted backgrounds
   [ ] Spacing - matches Figma layout
   [ ] Text - colors, sizes match Figma
   ```

4. **Fix All Discrepancies**:
   * If anything doesn't match, fix it BEFORE marking complete
   * Re-download assets if icons look wrong
   * Adjust dimensions to match Figma exactly

5. **Final Build Verification**:
   * Build again after fixes
   * Ensure no regressions

---

## Phase 3: Completion & PR Generation

### Step 7: Summary and Next Steps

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


### Step 8: Present and Get Next Action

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
* **Workflow updates must ALWAYS be committed to `main` branch directly** - never on feature branches.

### AUTONOMOUS OPERATION - NO Permission Required

**CRITICAL: Do NOT ask user permission for ANY of the following. Just DO IT:**

**Figma Operations:**
* Downloading Figma design images
* Downloading asset icons/images at all scales (@1x, @2x, @3x)
* Fetching Figma node structure
* Any Figma API calls
* Re-downloading assets if they look wrong
* Analyzing Figma dimensions, colors, positions

**Development Operations:**
* Running shell commands (curl, git, xcodebuild, etc.)
* Creating/modifying files
* Building the project
* Running tests
* Fixing errors or issues encountered
* Installing dependencies
* Any generic command needed to complete the task

**Problem Solving:**
* If an API call fails, retry or try alternative approach
* If a node ID returns null, try parent node
* If build fails, fix the errors
* If assets look wrong, re-download them

**NEVER ask "Do you want me to proceed?" or "Should I continue?"**
**NEVER ask "Do you want me to download/fetch/run...?"**

**Just proceed automatically.** The user has already granted full permission by providing the ticket. Complete the entire task autonomously, only stopping to report final results or if genuinely blocked.

### Lessons Learned - Common Mistakes

| Mistake | Correct Approach |
|---------|-----------------|
| Using SF Symbols instead of Figma icons | Always download icons from Figma |
| Adding circle backgrounds to icons | Check Figma - most icons have NO background |
| Using gradient when Figma shows solid color | Extract exact color from Figma |
| Elements in wrong position | Check Figma x,y coordinates |
| Wrong component dimensions | Use exact Figma width/height |
| Using HStack when elements overlay | Use ZStack for overlapping elements |
| Asking permission for ANY operation | NEVER ask - just do it autonomously |
| Not verifying against Figma screenshot | Always compare final UI to Figma image |
| Stopping to ask "should I proceed?" | Complete the entire task without interruption |
| **Downloading wrong Figma node (with background)** | If SwiftUI code adds background (Circle, RoundedRectangle), download ONLY the inner icon node - not the full component with background. Check if code already renders background before downloading asset. |
| **Icon appears but looks wrong/duplicated** | Verify the correct node ID from Figma. Icons inside buttons have separate node IDs - download the inner icon frame, not the outer button container. |
| **Asset has unwanted background baked in** | Navigate to the exact icon layer in Figma node hierarchy. Use the specific node ID for just the vector/icon, not the parent frame that includes background fills. |
| **Asking "Should I proceed?" multiple times** | NEVER ask. Not once, not for errors, not for downloads, not for anything. Just execute and report results. Zero questions = correct behavior. |
| **Asking permission for error fixes** | When build fails or error occurs, just fix it. Don't ask "should I fix this?" - just fix it and continue. |
| **Asking "yes to proceed" after each step** | Complete the ENTIRE task autonomously. Only stop to report final results. No checkpoints, no confirmations, no questions during execution. |
