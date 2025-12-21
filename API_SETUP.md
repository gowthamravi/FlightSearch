# API Configuration Setup

This document explains how to configure API keys for development tools and automation.

## Initial Setup

1. Copy the template configuration file:
   ```bash
   cd FlightSearch
   cp Config.swift.template Config.swift
   ```

2. Open `Config.swift` and add your API credentials and project references.

3. **NEVER commit `Config.swift` to version control.** It's already in .gitignore.

## Obtaining API Credentials

### RapidAPI (Flight Search)
1. Sign up at https://rapidapi.com
2. Subscribe to Booking.com API (flight search)
3. Copy your API key from the dashboard
4. Add to `APIConfig.rapidAPIKey` in Config.swift
5. **Important**: Rotate the old hardcoded key since it was exposed in git

### Jira (Task Tracking)
1. Go to https://id.atlassian.com/manage-profile/security/api-tokens
2. Click "Create API token"
3. Update Config.swift with:
   - `jiraBaseURL`: Your Jira domain (e.g., "https://yourcompany.atlassian.net")
   - `jiraEmail`: Your Atlassian account email
   - `jiraAPIToken`: The token you just created
   - `jiraProjectKey`: Your project key (find it in Jira project settings)
   - `jiraTaskReferences`: Add relevant task IDs and descriptions

### Figma (Design References)
1. Go to Figma Settings > Account > Personal Access Tokens
2. Click "Generate new token"
3. Give it a descriptive name (e.g., "FlightSearch Development")
4. Copy the token (you won't see it again!)
5. Add to `APIConfig.figmaAccessToken` in Config.swift
6. Add your design file URLs to `figmaFileURLs` dictionary

### GitHub (Git Operations)
1. Go to GitHub Settings > Developer settings > Personal access tokens > Tokens (classic)
2. Click "Generate new token (classic)"
3. Select scopes:
   - `repo` (Full control of private repositories) - for push/pull operations
   - `workflow` (Update GitHub Action workflows) - if using GitHub Actions
4. Copy the token
5. Update Config.swift with:
   - `githubAccessToken`: Your personal access token
   - `githubUsername`: Your GitHub username
   - `githubRepoOwner`: Repository owner (your username or organization)
   - `githubRepoName`: Repository name

## Using the Configuration

### In Xcode
The Config.swift file is automatically imported and available throughout the project via `APIConfig.*` static properties.

### In Command-Line Scripts
You can create shell scripts that read from Config.swift or use git directly with the token:

```bash
# Using GitHub token for git operations
git remote set-url origin https://YOUR_GITHUB_TOKEN@github.com/owner/repo.git
git push
```

### In Automation Tools
Your API tokens in Config.swift can be used by:
- Build scripts
- Fastlane configurations
- CI/CD pipelines (use environment variables instead for CI)
- Custom automation tools

## Security Notes

- Config.swift is gitignored and will not be committed
- Never share your API keys or commit them to version control
- Rotate keys immediately if accidentally exposed
- For production/CI environments, use environment variables instead of Config.swift
- The old RapidAPI key from Requests.swift is in git history - consider rotating it

## Project References

After setup, your Config.swift will contain:
- **Jira tasks**: Quick reference to related tasks for this project
- **Figma designs**: Links to design files and specifications
- **GitHub repo**: Repository information for git operations

These references help you quickly access project resources during development.
