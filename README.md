# NOCTA

**Music, Made Visible.** A native macOS lyrics visualisation companion built with SwiftUI and AppKit.

> This milestone is an offline demo application. It does not connect to Apple Music, Spotify, or a third-party lyrics service, and the bundled sample lyrics are fictional demonstration content.

## Requirements
- macOS 14 or later
- Xcode 15+ / Swift 5.9+

## Run locally
```bash
swift package clean
swift run NOCTA
```

## Run tests
```bash
swift test
```

## Included in this milestone
- Native SwiftUI dashboard and menu bar companion
- Local demo library with three sample tracks
- Play, pause, previous, next and seek controls
- Timestamped line and word models with a playback-driven highlighting timeline
- Kinetic, Ambient and Focus style selection
- Floating Control Mode and click-through Minimal Mode
- Overlay playback controls
- Persistent appearance preferences using UserDefaults
- First-launch onboarding
- Playback and overlay keyboard shortcuts
- Unit tests for demo catalogue and timestamp ordering

## Deliberately not included
- Apple Music / MusicKit connection
- Spotify connection
- External lyrics provider or licensed catalogue
- Real audio playback: the built-in player is a visual timeline simulator for validating synchronisation and overlay behaviour
- Launch-at-login registration: the setting is currently a preference placeholder and does not register a Login Item

## Project structure
- `Core/Models`: lyric and demo-track data
- `Core/Protocols`: future provider abstraction
- `App`: app entry point and shared application state
- `Features/Dashboard`: dashboard and menu bar UI
- `Features/Overlay`: floating lyrics windows
- `Features/Settings`: preferences
- `Features/Onboarding`: first-launch welcome flow

## Build and distribution
Use Xcode to create a signed macOS app archive after validating the package on a Mac. Configure the final bundle identifier, signing team, sandbox and distribution settings before release. This repository is a Swift Package executable, not yet a notarised distribution artifact.

## Provider and rights notes
Future music adapters must use documented, permitted APIs. Spotify synchronised-lyrics use must be reviewed against current platform terms and any required written approvals. Any production lyrics catalogue must be licensed for commercial display and provide the required timestamp granularity.
