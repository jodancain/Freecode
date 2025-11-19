# Freecode

This repository contains a SwiftUI-based concept app inspired by Working Copy. It demonstrates how an iOS app could connect to GitHub, clone repositories locally, edit files, and push changes back upstream.

## Structure

```
WorkingCopyApp/
├── Models/
├── Services/
├── ViewModels/
├── Views/
└── WorkingCopyApp.swift
```

- **Models** define basic domain objects like `Repository`.
- **Services** wrap remote GitHub API access and on-device git commands.
- **ViewModels** expose asynchronous operations to SwiftUI and keep UI state consistent.
- **Views** include the repository list, detail screen, and a lightweight UIKit-backed code editor view.

## Key Features

- Authenticate with a GitHub personal access token and list accessible repositories.
- Clone repositories into the app's documents directory using `GitService`.
- Edit files inside repositories via the in-app editor, stage/commit/push/pull changes, and see sync timestamps.

> **Note**: This project demonstrates architecture and UI only. Wire it up to a proper Xcode project with signing entitlements to run on-device.
