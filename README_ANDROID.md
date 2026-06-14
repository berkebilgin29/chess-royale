# chess2 — Android Build Guide

## Prerequisites

- Flutter SDK (3.44+)
- Android SDK 36+ with Build-Tools 28.0.3+
- Android emulator or physical device
- Java 17+

## Running on Emulator/Device

```bash
# List available devices
flutter devices

# Run on connected device
flutter run

# Run on specific device
flutter run -d <device-id>
```

## Building Debug APK

```bash
flutter build apk --debug
# Output: build/app/outputs/flutter-apk/app-debug.apk
```

## Building Release AAB (for Play Store)

```bash
# First, configure signing in android/app/build.gradle.kts
# Then:
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

## Testing Different Screen Sizes

Use Android emulator with these profiles:
- **360×800** — Small phone (e.g., Samsung Galaxy S10e)
- **390×844** — Standard phone (e.g., iPhone 14)
- **414×896** — Large phone (e.g., iPhone 11 Pro Max)

The app is locked to portrait orientation.

## Replacing Design Assets

All asset paths are defined in `lib/theme/chess2_assets.dart`.

### Asset Directory Structure

```
assets/
├── images/
│   ├── backgrounds/     # Menu and game backgrounds
│   ├── pieces/          # Chess piece sprites (player + opponent)
│   ├── board/           # Board tiles, frame, highlights
│   ├── ui/              # UI elements, buttons, panels
│   ├── avatars/         # Player/opponent avatars
│   ├── effects/         # Win/lose effects
│   └── logo/            # Game logo
└── audio/               # Sound effects (future)
```

### Expected Assets (drop-in replacements)

| Asset | File Name | Notes |
|-------|-----------|-------|
| Logo | `chess2_logo.png` | Main game logo |
| Menu BG | `chess2_bg_main_menu.png` | Main menu background |
| Game BG | `chess2_bg_game.png` | Battle background |
| Board Frame | `chess2_board_frame.png` | Board border |
| Light Tile | `chess2_tile_light.png` | Light board cell |
| Dark Tile | `chess2_tile_dark.png` | Dark board cell |
| Player Pieces | `chess2_piece_[type]_player.png` | King, Queen, Rook, Bishop, Knight, Pawn |
| Opponent Pieces | `chess2_piece_[type]_opponent.png` | Same types, opponent style |
| Avatars | `chess2_avatar_01.png` etc. | Player/opponent avatars |
| Win Badge | `chess2_result_win.png` | Victory display |
| Lose Badge | `chess2_result_lose.png` | Defeat display |

### Theme Customization

All colors, gradients, shadows, text styles, and spacing are in `lib/theme/chess2_theme.dart`.

## Configuration

| Setting | Location | Current Value |
|---------|----------|---------------|
| App Name | `android/app/src/main/AndroidManifest.xml` | chess2 |
| Package ID | `android/app/build.gradle.kts` | com.yourstudio.chess2 |
| Orientation | AndroidManifest.xml | portrait |
| Min SDK | build.gradle.kts | Flutter default |

## Before Store Release

1. Replace all placeholder assets with final art
2. Add real audio files
3. Configure app signing
4. Set proper version number in `pubspec.yaml`
5. Add proper app icon (`flutter_launcher_icons` package)
6. Add splash screen config (`flutter_native_splash` package)
7. Add privacy policy URL
8. Test on 3+ real devices
9. Run `flutter build appbundle --release`
