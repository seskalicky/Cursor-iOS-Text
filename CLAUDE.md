# CLAUDE.md — Cursor iOS Text

## Build & Run

The project name contains spaces — always quote paths in CLI commands.

```bash
# Build
xcodebuild -project "Cursor iOS Text.xcodeproj" -scheme "Cursor iOS Text" -sdk iphonesimulator build

# Run tests
xcodebuild -project "Cursor iOS Text.xcodeproj" -scheme "Cursor iOS Text" -sdk iphonesimulator test
```

## Architecture

SwiftUI + Core Data single-view template app (Xcode default). The Core Data model has a single `Item` entity with a `timestamp` attribute.

## Key Files

| File | Role |
|------|------|
| `Cursor iOS Text/Cursor_iOS_TextApp.swift` | App entry point, injects Core Data managed object context |
| `Cursor iOS Text/ContentView.swift` | Main (and only) view — lists Items with add/delete |
| `Cursor iOS Text/Persistence.swift` | `PersistenceController` — Core Data stack setup, preview helper |
| `Cursor iOS Text/Cursor_iOS_Text.xcdatamodeld/` | Core Data model (single `Item` entity) |
| `Cursor iOS TextTests/` | Unit tests |
| `Cursor iOS TextUITests/` | UI tests |
