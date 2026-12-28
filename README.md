# Worship Team Hub — Mobile (Flutter)

Native Android companion to the web app at `worship-team-hub.vercel.app`. Same Supabase backend, offline-first.

## What it does

- Song library with ChordPro charts: transpose, capo, text size, auto-scroll
- Setlists with drag-reorder, plus a full-screen Perform mode that keeps the screen on
- Schedule, announcements, devotions, prayer requests, team list
- Practice tools: tuner, metronome, backing track, quizzes
- Works offline: everything is read from a local database, and most edits made
  offline are queued and sent on reconnect
- Push notifications and "you're serving tomorrow" reminders
- Tells people when a newer release is on GitHub

## Setup

1. Install Flutter (3.47+) and Java 17+ — https://docs.flutter.dev/get-started/install
2. `flutter doctor` — fix any Android toolchain issues
3. Clone this repo into your workspace
4. `flutter pub get`
5. Put your Firebase project's `google-services.json` in `android/app/`. The Android build needs it; git ignores it.

## Running

This app reads its Supabase config from `--dart-define` flags at build time. Never commit real keys.

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJhbG...
```

Tip: put those into a launch config (VS Code) or a shell alias so you don't retype them.

### VS Code (.vscode/launch.json)

```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "worship-team-hub (dev)",
      "type": "dart",
      "request": "launch",
      "program": "lib/main.dart",
      "args": [
        "--dart-define=SUPABASE_URL=https://YOUR.supabase.co",
        "--dart-define=SUPABASE_ANON_KEY=eyJhbG..."
      ]
    }
  ]
}
```

## Building a release APK

```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://YOUR.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJhbG...
```

Output lands at `build/app/outputs/flutter-apk/app-release.apk`.

Sideload to a phone with ADB:
```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

For Play Store distribution, follow https://docs.flutter.dev/deployment/android to set up signing.

### Signing

Release builds are signed with the key named in `android/key.properties`.
Without that file they fall back to the debug key. Phones refuse an update
signed with a different key, so every public release must use the same one.

The key, its passwords, `google-services.json` and the live database settings
(`dart-defines.json`) are in `android/signing.tar.enc`, encrypted (AES-256). On a new computer, put the
recovery password in a file outside this repo and run this from the project root:

```bash
openssl enc -d -aes-256-cbc -pbkdf2 -iter 600000 -md sha256 \
  -in android/signing.tar.enc -pass file:/path/to/recovery-password.txt \
  | tar -x -C android
```

Then build with
`flutter build apk --release --dart-define-from-file=android/dart-defines.json`.

Git ignores the four restored files. Never commit them or the recovery
password: this repo is public. 0.2.4 and older used a key that is lost, so those
phones must uninstall the app once before installing 0.2.5 or newer.

### Publishing an update

1. Raise both numbers of `version` in `pubspec.yaml` (`0.2.5+24` → `0.2.6+25`)
   and push to `main`.
2. GitHub tests, builds and signs it (`.github/workflows/release.yml`, using the
   `SIGNING_RECOVERY_PASSWORD` secret) and leaves a **draft** under Releases.
3. Open the draft, write what changed and press **Publish release**. Only then
   does the app tell people. The notes show in its update popup as plain text.

## Tests

```bash
flutter analyze
flutter test
```

## Project layout

```
lib/
├── main.dart       # Entry: Supabase.initialize + ProviderScope
├── app.dart        # MaterialApp.router with theme + AuroraBackground
├── core/           # env, theme, router, push, reminders, update checker
├── data/
│   ├── db/         # Drift tables and queries (the local database)
│   └── sync/       # Pulls from Supabase, queues offline writes
└── features/       # One folder per area, screens in ui/
    └── songs/chordpro/  # Chart parser and transposer
```

## Backend contract

This app talks to the same Supabase project as the web app — see the web repo for the schema (`supabase/migrations/`) and RLS policies. Don't run migrations from this app; that's the web repo's responsibility.

## Conventions

- Riverpod for state. Avoid `setState` except for ephemeral form state.
- `go_router` for nav. Use `context.go('/path')` not `Navigator.push`.
- Screens read from Drift (local DB); Supabase is a sync source, not a UI dependency.
- Colors + typography come from `core/theme.dart` only — no inline hex codes elsewhere. Bright accents go through `Sanctuary.tone` so they stay readable in light mode.
