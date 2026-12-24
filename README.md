# SpideyMaddy

A SwiftUI menu bar timer for macOS 14 and later. Click the lightning bolt, choose Spider-Man, Batman or Superman, and type up to 140 characters. Choose a date or a quick interval and click **Add reminder**. **Preview** shows the animation without scheduling anything.

Each reminder keeps its own message and hero. Use the × beside an upcoming reminder to cancel it. Overlapping alerts appear one at a time for about ten seconds each. Reduce Motion replaces the swing with a fade.

## Run locally

Open `SpideyMaddy.xcodeproj` in Xcode 26 or later, select My Mac and run the SpideyMaddy scheme. Use Sign to Run Locally if prompted. To build from Terminal with Xcode selected:

```sh
xcodebuild -scheme SpideyMaddy -configuration Release -derivedDataPath .build \
  CODE_SIGN_IDENTITY=- CODE_SIGN_STYLE=Manual DEVELOPMENT_TEAM= build
open .build/Build/Products/Release/SpideyMaddy.app
```

Keep the app running for timely alerts. Pending messages live in local UserDefaults and are removed once handed to the overlay queue. Missed reminders are checked on wake or relaunch. Quitting during a batch discards any alerts already handed to the overlay. These overlays can appear during screen sharing.

## Development

- Core contains the reminder model, persistent queue and one active timer for the earliest deadline.
- ContentView contains the editor and cancellation controls.
- Overlay owns the click-through panel and animations.
- SpideyMaddyApp listens for wake and system clock changes.

Run the scheduling checks from the repository root:

```sh
mkdir -p .build
swiftc SpideyMaddy/Core/*.swift Tests/ReminderTests.swift -o .build/checks && .build/checks
```

For a manual check, preview each hero, enable Reduce Motion and preview again. Schedule two messages for the same minute, quit and reopen before they fire. Confirm both appear in order without stealing focus.

## Sharing

A local build uses an ad hoc signature. For a downloadable release, review [Apple’s notarization guide](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution) and confirm redistribution rights for the supplied artwork before publishing it.
