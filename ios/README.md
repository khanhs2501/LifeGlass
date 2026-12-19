# LifeGlass iOS — SwiftUI + WidgetKit

A native iPhone app and Home Screen widget in a dark, layered glass-inspired style.

## Included
- Small, medium and large Home Screen widget layouts.
- Live clock and date, task completion, hydration progress.
- SwiftUI companion app for editing tasks and logging water.
- Shared App Group storage between app and widget.

## Build
1. Open this folder on a Mac with Xcode 15 or later.
2. Install XcodeGen: `brew install xcodegen`.
3. Run `cd ios && xcodegen generate`.
4. Open `LifeGlass.xcodeproj`, select the LifeGlass scheme and a signing Team.
5. Enable the App Group `group.com.khanhs2501.LifeGlass` for both targets in your Apple Developer account.
6. Build and run on your iPhone.

The GitHub Actions workflow validates compilation on an iOS Simulator. It does not create an installable signed IPA. An IPA requires Apple code-signing credentials and provisioning for the app and widget extension.

## Add the widget
After installing the app, long-press the Home Screen → Edit → Add Widget → LifeGlass → choose Small, Medium or Large.
