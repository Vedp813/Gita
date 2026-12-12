# Enabling iOS Home & Lock Screen Widgets in Xcode (2-Minute Setup)

All SwiftUI WidgetKit code (Small, Medium, Large, Lock Screen `.accessoryRectangular`, deep-linking to the exact shlok, and iOS 17+ interactive **Next Shlok** button) is already written inside `ios/GitaShlokWidget/`.

Android widgets work automatically with `flutter build apk` / `flutter run`. On iOS, Apple requires adding the Widget Extension target and App Group under your Xcode signing team:

1. Open `Bhagavad_Gita/ios/Runner.xcworkspace` in **Xcode**.
2. Go to **File → New → Target… → Widget Extension** → name it `GitaShlokWidget` (uncheck *Include Live Activity* / *Include Control*), then click **Finish** (click **Activate** if prompted).
3. Replace the generated `.swift` files inside `GitaShlokWidget` with the files already in `ios/GitaShlokWidget/`:
   - `GitaShlokWidget.swift`
   - `GitaShlokWidgetBundle.swift`
4. Enable the shared **App Group** on **BOTH** targets (`Runner` AND `GitaShlokWidget`):
   - Select **Runner** → **Signing & Capabilities** → **+ Capability** → **App Groups** → add `group.com.app.gita.shlok`.
   - Select **GitaShlokWidget** → **Signing & Capabilities** → **+ Capability** → **App Groups** → add `group.com.app.gita.shlok`.
5. Run the app on your iPhone/Simulator, then long-press the iPhone Home Screen → **+** → **Bhagavad Gita** → choose Small, Medium, Large, or Lock Screen!
