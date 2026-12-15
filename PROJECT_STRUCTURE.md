# Project Structure

This is the initial repository layout for Mockingbird. It establishes boundaries without prematurely creating Xcode targets, Swift packages, or implementation code.

```text
Mockingbird/
├── App/
│   └── MockingbirdApp/              # iOS app target, app lifecycle, composition root
├── Packages/
│   ├── MockingbirdDomain/           # Domain models and contracts
│   ├── MockingbirdDatabase/         # GRDB database, records, migrations
│   ├── MockingbirdLibrary/          # Importing, scanning, indexing, library services
│   ├── MockingbirdAudio/            # Playback engine, queue, audio session, decoders
│   └── MockingbirdDesignSystem/     # Design tokens, reusable UI, brand assets
├── Documentation/
│   ├── Architecture/                # System and module architecture
│   └── Decisions/                   # Architecture Decision Records
├── Scripts/                         # Build and maintenance scripts
├── README.md
└── PROJECT_STRUCTURE.md
```

## Module responsibilities

- **MockingbirdApp:** SwiftUI app entry point, dependency composition, navigation, and feature assembly.
- **MockingbirdDomain:** Framework-independent music entities, value types, and repository/service contracts.
- **MockingbirdDatabase:** SQLite persistence using GRDB, database records, migrations, and query implementations.
- **MockingbirdLibrary:** File import, metadata extraction coordination, library scanning, indexing, and playlist/library operations.
- **MockingbirdAudio:** Playback coordination, queue state, audio-session handling, format decoder integration, and system media controls.
- **MockingbirdDesignSystem:** Color, typography, spacing, reusable components, and Mockingbird visual identity.

## Dependency direction

The app target composes the modules. Domain contracts should remain independent of UI and persistence frameworks. Database and audio implementations should not be accessed directly by SwiftUI views; expose application-facing interfaces instead.

Avoid circular dependencies. Add a module only when there is a clear responsibility and a real dependency boundary.

## Platform baseline

- iOS 26.0+
- Swift
- SwiftUI
- Swift Package Manager

## Current status

This is a directory scaffold only. Xcode project files, Swift package manifests, source files, and tests will be added when the architecture and initial implementation are established.
