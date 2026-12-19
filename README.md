# LyricFlow — macOS foundation

A native macOS music-lyrics companion. This is an early foundation scaffold, not a production-ready release.

## Requirements
- macOS 14+
- Xcode 15+ (or a compatible Swift 5.9+ toolchain)

## Run
1. Open Terminal.
2. `cd` into this folder.
3. Run `swift run`.

For a distributable `.app`, create an Xcode macOS App target and add the `Sources/LyricFlow` files, or use a packaging workflow once the product identity and signing setup are finalized.

## Current scope
- SwiftUI dashboard
- Menu bar controls
- Floating, transparent, click-through lyrics panel
- Settings placeholder
- Provider protocol and playback model
- Demo track and placeholder lyrics

## Important integration notes
- Apple Music: integrate through MusicKit after configuring the required entitlements, authorization purpose string, developer credentials where needed, and reviewing Apple's terms.
- Spotify: commercial synchronized-lyrics support is approval-gated. Do not scrape Spotify, inspect its private app data, or synchronize Spotify streams with third-party lyrics without written authorization.
- Lyrics: use a provider with explicit commercial rights and word-level timestamps. Do not scrape lyric websites.

## Next milestones
1. Confirm brand/product name and macOS minimum version.
2. Validate the scaffold on the target Mac with Xcode.
3. Add onboarding, settings navigation, and launch-at-login implementation.
4. Implement a permitted Apple Music playback source.
5. Select a commercially licensed timestamped lyrics provider.
