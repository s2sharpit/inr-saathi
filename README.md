# INR Saathi

A simple, private tracker for people on **warfarin**: log INR test results, mark daily doses, get dose reminders and keep notes for the doctor. Built for India, in **English and Hindi**, Android first.

**[⬇ Download the latest APK](https://github.com/s2sharpit/inr-saathi/releases/latest/download/inr-saathi.apk)** (Android 7.0+). All versions and changes: [Releases](https://github.com/s2sharpit/inr-saathi/releases).

> **Medical disclaimer:** INR Saathi is for tracking only. It does not give dose advice and does not replace a doctor. Always ask your doctor before changing a dose.

## Features

- **INR readings:** log results with a date and note. Each reading is coloured by your target range (below, within or above), and you can see a trend chart and time in range.
- **Doses:** mark today's dose as taken with one tap and undo it if needed. The dose can be any amount from 0.25 to 20 mg. A week strip shows the last few days.
- **Reminders:** a daily dose notification with **Taken** and **Snooze** buttons and an optional follow-up an hour later. They keep working after a reboot.
- **Notes:** free-text health notes, such as a missed dose, a new medicine or symptoms.
- **Record integrity:** entries can be edited for 24 hours after saving and are view-only after that.
- **Profile:** target INR range, medicine, dose time and doctor. Language (Phone, English or हिन्दी) and theme (Phone, Light or Dark).
- **Private by design:** no account and no server. All data stays in a local database on the phone.

## Status

The app is in **closed testing** on Google Play (version `0.y.z`). Each version is also published on **[GitHub Releases](https://github.com/s2sharpit/inr-saathi/releases)** with its changelog and a signed APK that can be installed directly. Planned work, open questions and the roadmap are in the **[product requirements document](docs/PRD.md)**.

## Tech stack

| Area | Choice |
|---|---|
| App | Flutter 3.47 (Dart ^3.9), Material 3, custom "calm glass" teal theme |
| Database | [drift](https://drift.simonbinder.eu/) (SQLite) through `drift_flutter`; repository classes in `lib/data/` |
| Notifications | `flutter_local_notifications` + `timezone` (exact alarms when allowed) |
| Languages | Flutter `gen-l10n` with ARB files (`lib/l10n/app_en.arb`, `app_hi.arb`) |
| CI/CD | GitHub Actions, release-please, upload to Google Play |

There's no state-management package. Screens watch drift query streams through `StreamBuilder`, so a change saved anywhere, including from a notification button, updates every screen.

## Project layout

```
lib/
  main.dart           App start, theme and language, routing by profile
  data/               drift tables (database.dart) and repositories
  logic/              Pure Dart rules: dose parsing, dose status, TTR, reminder plan, edit lock
  services/           Dose reminders (notifications and background actions)
  screens/            Welcome, profile, About, tab shell and tabs (Today, INR, Doses, History)
  widgets/            Cards, entry sheets, charts, reminder and profile widgets
  theme/              Colours, glass tokens, INR band colours
  l10n/               ARB strings and generated localizations
test/                 Unit tests for logic and repositories
docs/                 PRD, release guide, Play Store assets and privacy policy
```

One identifier is used everywhere: the Dart package `inrsaathi`, the app ID `dev.s2sharpit.inrsaathi` (Android, iOS, macOS, Linux) and the database file `inrsaathi.sqlite`.

## Getting started

Requirements: the Flutter SDK (stable, 3.47) and an Android device or emulator.

```bash
flutter pub get
flutter run
```

After adding a package with native code, stop the app and run it again. Hot reload doesn't load new plugins.

### Code generation

```bash
# After changing drift tables in lib/data/database.dart
dart run build_runner build --delete-conflicting-outputs

# After changing strings in lib/l10n/*.arb
flutter gen-l10n
```

Add every new string to **both** `app_en.arb` and `app_hi.arb`.

### Checks

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

CI runs the same checks on every pull request.

## Releasing

- Pull requests run checks only.
- Every push to `main` uploads a build to Play **Internal testing**.
- Merging the release-please "chore(main): release 0.x.y" PR uploads to **Closed testing** and creates a **GitHub release** (tag `v0.x.y`) with the changelog and the signed APK.
- Version codes are set by CI, so don't bump `+N` in `pubspec.yaml`.
- Use [Conventional Commits](https://www.conventionalcommits.org/): `feat:` and `fix:` drive the version and the changelog.

Setup, signing and troubleshooting: **[docs/RELEASING.md](docs/RELEASING.md)**.

## Documentation

- [Product requirements (PRD)](docs/PRD.md): requirements, status of each feature and the roadmap
- [Releasing](docs/RELEASING.md): CI/CD, signing and Play tracks
- [Changelog](CHANGELOG.md)
- [Privacy policy](docs/store/privacy-policy.html)

---

Built by [s2sharpit](https://s2sharpit.dev).
