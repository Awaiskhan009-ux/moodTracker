# 🎭 Mood Tracker

A Flutter web app where you can tap to log how you feel, see your past 7 entries in a horizontal scrollable timeline, and tap any past entry to see it animate briefly.

**Live Demo:** [https://mood-tracker-YOUR-PROJECT.web.app](https://mood-tracker-YOUR-PROJECT.web.app)

---

## Features

- **5 Mood Expressions** — Ecstatic, Happy, Neutral, Sad, Awful
- **CustomPainter Faces** — Every face is drawn from scratch using `drawCircle`, `drawArc`, `drawPath`, and `drawLine`. No images, emojis, or icon fonts
- **Horizontal Scrollable Timeline** — Shows the last 7 entries with date, drawn face, and color accent per mood
- **Tap to Animate** — Any timeline entry pulses with a scale + glow animation when tapped
- **Persistent Storage** — Entries survive page refresh via `shared_preferences`
- **Dark glassmorphism UI** — Ambient gradient background, subtle blobs, smooth transitions

---

## State Management

This app uses a simple **ChangeNotifier + manual `setState`** approach (no external state library):

- `MoodProvider extends ChangeNotifier` holds the list of `MoodEntry` objects
- It loads from and saves to `SharedPreferences` on every mutation
- `HomeScreen` calls `_provider.addListener(_refresh)` and rebuilds on any change
- This is intentionally lightweight — the app is single-screen with a small data set

**Why not Riverpod/Bloc?** For a focused task like this, adding a full state management library would be over-engineering. The ChangeNotifier pattern is idiomatic Flutter and sufficient here.

---

## CustomPainter Faces

All faces live in `lib/painters/mood_face_painter.dart`. Each `MoodType` has a dedicated private drawing method:

| Mood | Eyes | Eyebrows | Mouth | Extras |
|---|---|---|---|---|
| **Ecstatic** | Closed arc (happy squint) | — | Wide open arc + teeth | Cheek blush, sparkles |
| **Happy** | Filled circles | Gentle arch upward | Medium smile arc | — |
| **Neutral** | Filled circles | Flat horizontal lines | Straight line | — |
| **Sad** | Filled circles | Angled inward/down | Inverted arc (frown) | Teardrop |
| **Awful** | X marks | Heavy V-scowl | Jagged wavy path | Sweat drop |

All drawn using:
- `drawCircle` — eyes, face body, cheeks, glow
- `drawArc` — smiles, frowns, squinting eyes, eyebrows
- `drawLine` — neutral mouth, flat brows, X-eyes
- `drawPath` (with `quadraticBezierTo`) — teardrops, sweat drops, wavy mouth
- `RadialGradient` shader on the face fill for depth

The `animationValue` parameter controls a glow fade that plays on the initial log action.

---

## Animations

| Trigger | Animation |
|---|---|
| Tap any timeline card | Scale pulse (1.0 → 1.25 → 1.0 with elastic ease) |
| Logging a new mood | Success banner fades in with animated face |
| App load | Full screen fade in |
| Hovering mood selector | Scale + glow ring (CSS-like hover via MouseRegion) |

---

## What I'd Improve With More Time

1. **Note/tag input** — A small text field to add context to each mood entry ("rough meeting", "great workout")
2. **Weekly chart** — A bar or line chart showing mood trends over time using `CustomPainter` or `fl_chart`
3. **Haptic feedback** — `HapticFeedback.lightImpact()` on mood tap for tactile response on mobile

---

## Project Structure

```
lib/
├── main.dart                  # Entry point
├── app.dart                   # MaterialApp + theme
├── models/
│   └── mood_model.dart        # MoodType enum + MoodEntry class
├── providers/
│   └── mood_provider.dart     # ChangeNotifier state management
├── painters/
│   └── mood_face_painter.dart # CustomPainter — all face drawing logic
├── widgets/
│   ├── mood_face_widget.dart  # Wrapper with pulse animation
│   ├── mood_selector.dart     # Row of tappable mood faces
│   └── timeline_entry_card.dart # Single timeline card
└── screens/
    └── home_screen.dart       # Single-screen app layout
```

---

## Running Locally

```bash
# Install dependencies
flutter pub get

# Run in Chrome
flutter run -d chrome

# Build for web
flutter build web --release
```

## Deploying to Firebase Hosting

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login
firebase login

# Initialize (select Hosting, set public dir to build/web)
firebase init

# Build the Flutter web app
flutter build web --release

# Deploy
firebase deploy
```

## Deploying to Vercel

```bash
# Install Vercel CLI
npm install -g vercel

# Build first
flutter build web --release

# Deploy the build/web folder
vercel build/web
```

---

## Dependencies

| Package | Purpose |
|---|---|
| `shared_preferences: ^2.2.2` | Persist mood entries in browser localStorage |
| `intl: ^0.18.1` | Format date/time strings in timeline cards |
