# chess2

**chess2** is a mobile, portrait, 2.5D-style, draft-based chess battle game built with **Flutter + Flame**.

> Ordunu kur. Şahı ele geçir.

## 🎮 Game Concept

Build a chess army with a fixed 20-point budget, place pieces secretly on a 6×6 board, then battle a fake online opponent under equal rules. Capture the enemy King to win!

This is **NOT** classic chess — it's a collectible army-building chess battle game with a premium mobile game feel.

## ✨ Features

- **6 preset armies** — Balanced, Queen Rush, Rook Wall, Knight Attack, Heavy Strike, Swarm Control
- **Custom army drafting** — build your own with +/- controls, 20-point budget
- **Secret placement** — place pieces in your zone, opponent placement is hidden
- **Turn-based battle** — tap to select, highlight legal moves, capture pieces
- **Smart AI opponent** — prioritizes King capture, takes high-value pieces, advances
- **Fake matchmaking** — random opponent names, ratings, army selection
- **Full game flow** — Splash → Menu → Matchmaking → Draft → Placement → Battle → Result
- **Profile & stats** — tracks wins, losses, rating, win rate
- **Polished UI** — 2.5D royal chess kingdom theme, gold accents, gradients, animations

## 🛠 Tech Stack

- **Flutter 3.44.1** — Mobile app framework
- **Flame 1.37.0** — Game engine (planned for enhanced battle scene)
- **Dart 3.12.1** — Language
- **SharedPreferences** — Local persistence
- **No Firebase, no ads, no IAP, no server, no WebView**

## 📱 Screens

1. **Splash** — Logo animation, auto-navigate
2. **Main Menu** — Hero layout with play button and navigation
3. **Matchmaking** — Animated opponent search with VS emblem
4. **Draft / Decks** — Army building with presets and piece cards
5. **Placement** — Interactive board with piece tray
6. **Battle** — Turn-based gameplay with AI opponent
7. **Result** — Win/Loss display with stats
8. **Profile** — Player stats and name editing
9. **How To Play** — Rules explanation
10. **Settings** — Sound, animations, coordinates toggles

## 🎨 Design System

All visuals are defined in:
- `lib/theme/chess2_theme.dart` — Colors, gradients, shadows, text styles, spacing
- `lib/theme/chess2_assets.dart` — Asset path constants for easy replacement

## 🚀 Quick Start

```bash
# Ensure Flutter is installed
flutter --version

# Get dependencies
flutter pub get

# Run on connected device/emulator
flutter run

# Analyze code
flutter analyze
```

## 📄 License

MIT
